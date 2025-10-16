function [lap] = plot3Dsens_mass_energy(obj,parameters,endurance,autox,limit_type)

if ~exist('limit_type', 'var')
    limit_type = 'power_limited';
end

comment = limit_type;

%% Values to Edit
steps = 5; % Begin with 2 steps to get the marginal values, than use 5
comp_steps = 6; % number of compeditors, use uneven numbers
akku_llim = 25000; % min Power for powerlimited [W]
akku_ulim = 80000; % max Power
topspeed_llim = 60; % min Speed for speedlimited [km/h]
topspeed_ulim = 95; % max Speed
mass_llim = 145;
mass_ulim = 190;
%% 

% hockenheim: 68-135 km/h
% east21_endurance: 50-95 km/h
% fsa 62-105 km/h
%fsaa 60-95 km/h

energydichte = 0.160; %0.160 kWh/kg energy density of the relevant batterymass

% 24er Netto Battery Energy: 6,5kWh
% 24er Batteryweigth: 37,9kg for 6 Stacks + 2,716kg Housing = 40,616kg
% 6,5/40,616 = 0.160 kWh/kg
% Energydensity of the cells is 201 Wh/kg

par = parameters;
akku_limit = [];
topspeed_limit = [];
mass = [];
ind = 0;
laptime = [];
akku_size = [];

akku_lim = linspace(akku_llim,akku_ulim,steps);
mass_lim = linspace(mass_llim,mass_ulim,steps);
topspeed_lim = linspace(topspeed_llim,topspeed_ulim,steps)/3.6;

ref_masse = par.Mass_car;     %kg
ref_akku_size = -par.Battery.kapa; %kWh

%% Create Data-matrix for endurance

for i = 1:steps
    for j = 1:steps
        ind = ind +1;
        par.Mass = mass_lim(j)+par.Mass_driver;
        switch limit_type
            case 'power_limited'
                par.PowerTrain.akku_limit = akku_lim(i);
                par.PowerTrain.max_velocity = 120/3.6;
                write_log('chosen limit: power limited',2)
            case 'topspeed_limited'
                par.PowerTrain.max_velocity = topspeed_lim(i);
                par.PowerTrain.akku_limit = 80000;
                write_log('chosen limit: velocity limited',2)
            otherwise
                error('limit type must be either power_limited or topspeed_limited');
        end
        lap(ind) = obj.simulate(par,endurance);
        akku_limit = [akku_limit; akku_lim(i)];
        topspeed_limit = [topspeed_limit; topspeed_lim(i)];
        mass = [mass;mass_lim(j)];
        laptime = [laptime; lap(ind).laptime];
        akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
        write_log(sprintf('finished iteration %g/%g', ind, steps^2),1);
    end
end

% Create lookup table for laptime
[xi, yi] = meshgrid(linspace(min(akku_size,[], 'all'), max(akku_size,[], 'all'), 100), ...
    linspace(mass_llim, mass_ulim, 100));
F = scatteredInterpolant(akku_size, mass, laptime); %interpoliert die Rundenzeit
zi = F(xi, yi); %laptime

% Create lookup table for speedlimit
[xi2, yi2] = meshgrid(linspace(min(akku_size,[],'all'),max(akku_size,[], 'all'), 100), ...
    linspace(mass_llim, mass_ulim, 100));
F = scatteredInterpolant(akku_size, mass, topspeed_limit); %interpoliert das Speedlimit
zi2 = F(xi2, yi2); %speedlimit

% Search/interpolate laptime and speedlimit with given batterykapa and car
% mass

[ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_akku_size ref_masse]);
[ind_nearest2, ~] = dsearchn([xi2(:) yi2(:)], [ref_akku_size ref_masse]);

ref_laptime = zi(ind_nearest1);
ref_speedlimit = zi2(ind_nearest2);

%% Simulation competition

comp = competition(endurance,18,autox,'fsg');
comp_laptime = [];
ind = 0;
comp_cars = [];
cars_comp = {};
cars_no = 0;
energy = [];
mass_driver = 80;%kg

%Create compeditors whose battery sizes are distributed within a +-20%
%range around the value form the current paramterfile, carmass changing
%regarding to the battery size

for i = linspace(9,14,comp_steps)
    ind = ind+1;
    cars_no = ind;
    new_akku_size = ref_akku_size * (10/i); %ref_akku_size is negative
    par.Battery.kapa = -new_akku_size;
    new_Mass_car = (-new_akku_size+ref_akku_size)/energydichte + ref_masse;
    par.Mass_car = new_Mass_car;
    par.Mass_driver = mass_driver;
    par.Mass = new_Mass_car+mass_driver;

    %interpolate new speedlimit
    [ind_nearest2,~]=dsearchn([xi2(:) yi2(:)],[new_akku_size new_Mass_car]);
    new_speed_limit = zi2(ind_nearest2);
    par.PowerTrain.max_velocity = new_speed_limit;

    par.fuel_type = 'e85';
    cars_comp{ind} = par;
    car = contestant(sprintf('Car No.: %d',cars_no),cars_comp{ind});
    comp = comp.addCompetitor(car);
    write_log(sprintf('Car No.: %d was added to the competition',...
       cars_no));
end
write_log(sprintf('All cars where successfully added to the competition.'));

comp_points_cars = [];

write_log(sprintf('Starting simulation of competition.'));
comp = comp.calculateEndurance();
comp = comp.calculateAutoX();
comp = comp.calculateSkidPad();
comp = comp.calculateEfficiencyE();
comp = comp.calculateAccel();
write_log(sprintf('Finished competition simulation.'));

% showPoints and calculates total points
figure();
comp = comp.showPoints();
saveFig('concept_comparison_competition_FSG');
figure();
comp.showEnergyConsumed();
saveFig('concept_comparison_competition_energy_consumption_FSG');

l = 0;
while l < comp_steps  
    l = l+1;
    comp_points_cars(l,1) = comp.competitors(l,1).total_points;
    comp_used_energy(l,1)= comp.competitors(l,1).energy_consumption;
    comp_laptime(l,1) = comp.competitors(l,1).data.endurance.laptime;
end


%% Plot Rundenzeit über Energie und Masse einfach

figure();
% konturen2 = 69:1:80;%fsg
% konturen2 = 63:1:71; %fseast
konturen2 = 51:1:59; %fsa
[C, h] = contourf(-xi, yi, zi, konturen2, 'ShowText', 'on'); % Konturen mit Beschriftung
% [C, h] = contourf(-xi, yi, zi, 'ShowText', 'on'); % Konturen mit Beschriftung
title(['Rundenzeit Endurance[s] Strecke: ', endurance], 'Interpreter', 'none');
xlabel('Netto Akkugröße [kWh]');
clabel(C, h, 'FontName', 'Arial', 'FontSize', 20); % Schriftart ändern
ylabel('Fahrzeugmasse [kg]');
zlabel('laptime');
xlim([4.5, 8]);
% ylim([145, 190]);
saveFig('Akkugröße_Rundenzeit_Masse');


%% Plot Rundenzeit über Energie und Masse mit aktuellen Fahrzeug und Akkugeraden

figure();
[C, h] = contourf(-xi, yi, zi, konturen2, 'ShowText', 'on'); % Konturen mit Beschriftung
% [C, h] = contourf(-xi, yi, zi, 'ShowText', 'on'); % Konturen mit Beschriftung
clabel(C, h, 'FontName', 'Arial', 'FontSize', 20); % Schriftart ändern
title(['Rundenzeit Endurance[s] Strecke: ', endurance], 'Interpreter', 'none');
xlabel('Netto Akkugröße [kWh]');
ylabel('Fahrzeugmasse [kg]');
zlabel('laptime');
xlim([4.5, 8]);
ylim([145, 190]);
hold on;

% Zeigen Sie die gefundenen Werte an
fprintf('Für Masse %.2f kg und Akku-Größe %.2f kWh beträgt die interpolierte laptime %.2f Sekunden.\n', ref_masse, ref_akku_size, ref_laptime);

% Markiere aktuelles Auto
legend_text = strrep(par.filename, '_', '.');
h = scatter3(-ref_akku_size, ref_masse, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
set(h, 'DisplayName', 'TANKIA 2024'); % Legendenname für den Punkt
legend(h, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen

% Erstelle die Akkugerade
lower_akku_size = max(akku_size);  % da akku minus werte hat
lower_masse = ref_masse-abs(ref_akku_size-lower_akku_size)/energydichte;    % Beispielwert
[~, ind_nearest3] = min((mass - lower_masse).^2 + (akku_size - lower_akku_size).^2);
lower_laptime = laptime(ind_nearest3);

upper_akku_size = min(akku_size);  % Beispielwert
upper_masse = ref_masse+abs(ref_akku_size-upper_akku_size)/energydichte;    % Beispielwert
[~, ind_nearest4] = min((mass - upper_masse).^2 + (akku_size - upper_akku_size).^2);
upper_laptime = laptime(ind_nearest4);

% Zeichnen Sie eine gerade Linie zwischen den beiden Punkten
f = plot3([-upper_akku_size, -lower_akku_size], [upper_masse, lower_masse], [upper_laptime, lower_laptime], 'k--', 'LineWidth', 2);
set(f, 'DisplayName', 'Akkugerade');
saveFig('Akkugröße_Rundenzeit_Masse_Akkugerade');

%% Plot Speedlimit

figure();
zi3 = zi2 * 3.6; % Umrechnung in km/h
konturen = 55:5:110;
% [C, h] = contourf(-xi2, yi2, zi3, 'ShowText', 'on'); % Konturen mit Beschriftung
[C, h] = contourf(-xi2, yi2, zi3, konturen, 'ShowText', 'on'); % Konturen mit Beschriftung
clabel(C, h, 'FontName', 'Arial', 'FontSize', 20); % Schriftart ändern
xlim([4.5, 7.9]);
xlabel('Netto Akkugröße [kWh]');
ylabel('Fahrzeuggewicht [kg]');
zlabel('speedlimit [m/s]');
title(['Geschwindigkeitslimit Endurance[km/h] Strecke: ', endurance], 'Interpreter', 'none');
saveFig('Speedlimit');

%% Plot Rundenzeit über Energie und Masse mit aktuellen Fahrzeug und Akkugeraden und Bewerbspunkten

figure();
[C, h] = contourf(-xi, yi, zi, konturen2, 'ShowText', 'on'); % Konturen mit Beschriftung
% [C, h] = contourf(-xi, yi, zi, 'ShowText', 'on'); % Konturen mit Beschriftung
clabel(C, h, 'FontName', 'Arial', 'FontSize', 20); % Schriftart ändern

hold on;
h = scatter3(-ref_akku_size, ref_masse, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
set(h, 'DisplayName', 'TANKIA 2024'); 
f = plot3([-upper_akku_size, -lower_akku_size], [upper_masse, lower_masse], [upper_laptime, lower_laptime], 'k--', 'LineWidth', 2);
set(f, 'DisplayName', 'Energiedichte');

% Achsentitel in Schwarz
title(['Rundenzeit Endurance[s] Strecke: ', endurance], 'Interpreter', 'none', 'Color', 'k');
xlabel('Netto Akkugröße [kWh]', 'Color', 'k');
ylabel('Fahrzeugmasse [kg]', 'Color', 'k');

yyaxis right;
ax = gca; 
ax.YColor = [0, 0, 0.6]; % Rechte y-Achse blau einfärben mit RGB-Wert
k = plot3(-comp_used_energy, comp_points_cars, comp_laptime, 'o-', 'Color', [0, 0, 0.6], 'LineWidth', 2); % Linie blau einfärben mit RGB-Wert
set(k, 'DisplayName', 'Bewerbspunkte');

ylim([570, 640]); % Achsenlimits setzen
xlim([4.5, 8]);
grid on;

ylabel('Dynamische Bewerbspunkte', 'Color', [0, 0, 0.6]);
legend([h, f, k], {'TANKIA 2024', 'Akkugerade 160Wh/kg', 'Bewerbspunkte'}, 'Location', 'NorthWest');
saveFig('Akkugröße_Rundenzeit_Masse_Akkugerade_Bewerbspunkte');


dummy = 'a';
% saveFig([inputname(3), '_mass_vs_ps_akku_size_eff_0', num2str(parameters.Engine.efficiency_entladen*100,2),comment]);

end