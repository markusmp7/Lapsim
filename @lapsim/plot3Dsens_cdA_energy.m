function [lap] = plot3Dsens_cdA_energy(obj,parameters,track)

%% Values to Edit start

steps = 4; % Begin with 2 steps to get the marginal values, than use 5
topspeed_lim = [65,100]; % Speedlim for energy [km/h]; should be smaller 
% than maxspeed without limitation% max Speed
mass = [145,190];
cdA_lim = [1.2,2.2];

%% Values to Edit end

par = parameters;
topspeed_limit = [];
cdA = [];
ind = 0;
laptime = [];
akku_size = [];

topspeed_lim = linspace(topspeed_lim(1),topspeed_lim(2),steps)/3.6;
cdA_lim = linspace(cdA_lim(1),cdA_lim(2),steps);

ref_cdA = par.Aero.cD*par.Aero.FArea;     
ref_akku_size = -par.Battery.kapa; %kWh

for i = 1:steps
    for j = 1:steps
        ind = ind +1;
        par.Aero.FArea = 1;
        par.Aero.FArea_drson = 1;
        par.Aero.cD = cdA_lim(j);
        par.Aero.cD_drson = cdA_lim(j)*0.377+0.4286;
        % linear interpol von 1. cdA=1,38 & cdA_drson=0,95
        %                     2. clA=1,83 & cdA_drson=1,12
        par.PowerTrain.max_velocity = topspeed_lim(i);
        par.PowerTrain.akku_limit = 80000;

        lap(ind) = obj.simulate(par,track);
        topspeed_limit = [topspeed_limit; topspeed_lim(i)];
        cdA = [cdA;cdA_lim(j)];
        laptime = [laptime; lap(ind).laptime];
        akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
        write_log(sprintf('finished iteration %g/%g', ind, steps^2),1);
    end
end

%Erstelle Lookuptable für Laptime
[xi, yi] = meshgrid(linspace(min(akku_size,[], 'all'), max(akku_size,[], 'all'), 100), ...
    linspace(min(cdA_lim,[], 'all'),max(cdA_lim,[], 'all'), 100));
F = scatteredInterpolant(akku_size, cdA, laptime); %interpoliert die Rundenzeit
zi = F(xi, yi); %laptime

%Erstelle Lookuptable für Speedlimit
[xi2, yi2] = meshgrid(linspace(min(akku_size,[], 'all'), max(akku_size,[], 'all'), 100), ...
    linspace(min(cdA_lim,[], 'all'),max(cdA_lim,[], 'all'), 100));
F = scatteredInterpolant(akku_size, cdA, topspeed_limit); %interpoliert das Speedlimit
zi2 = F(xi2, yi2); %speedlimit

%Suche/Interpolier Laptime und Speedlimit bei gegebener Masse und Akkugröße
[ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_akku_size ref_cdA]);
[ind_nearest2, ~] = dsearchn([xi2(:) yi2(:)], [ref_akku_size ref_cdA]);

ref_laptime = zi(ind_nearest1);
ref_speedlimit = zi2(ind_nearest2);

%% Plot Rundenzeit über Energie und Masse einfach
% 1. Haupt-Plot wie gehabt
figure();
[C, h] = contourf(-xi, yi, zi, 'ShowText', 'on');
clabel(C, h, 'FontName', 'Arial', 'FontSize', 20);
title(['Rundenzeit für ', track,' [s]'], 'Interpreter', 'none');
xlabel('Netto Akkugröße [kWh]');
ylabel('cdA []');
zlabel('laptime');
grid on;
ylim([1.2, 2.2]);
hold on;

% 2. Markiere das Auto mit Punkt
h1 = scatter3(-ref_akku_size, ref_cdA, ref_laptime, ...
    100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', ...
    'Marker', 'o', 'LineWidth', 2);
set(h1, 'DisplayName', 'TANKIA 2024');

% 3. Zweiter, unsichtbarer Eintrag nur für Text
h2 = plot(nan, nan, 'k', 'LineStyle', 'none', 'Marker', 'none');
set(h2, 'DisplayName', 'cdA_{drs on} = cdA·0.377 + 0.4286');

% 4. Legende mit beiden Objekten
legend([h1, h2], 'Location', 'NorthEast');

% 5. Speichern
saveFig('Akkugröße_Rundenzeit_cdA');


%% Plot Speedlimit

figure();
zi3 = zi2 * 3.6; % Umrechnung in km/h
konturen = 60:5:110;
% [C, h] = contourf(-xi2, yi2, zi3, 'ShowText', 'on'); % Konturen mit Beschriftung
[C, h] = contourf(-xi2, yi2, zi3, konturen, 'ShowText', 'on'); % Konturen mit Beschriftung
clabel(C, h, 'FontName', 'Arial', 'FontSize', 16); % Schriftart ändern
xlim([4.5, 8.3]);
xlabel('Netto Akkugröße [kWh]');
ylabel('cDA []');
zlabel('speedlimit [m/s]');
title(['Geschwindigkeitslimit Endurance[km/h] Strecke: ', track], 'Interpreter', 'none');
saveFig('Speedlimit_cDA');

%% Simulation Gesamtpunkte am Bewerb
% 
% comp = competition(endurance,18,autox,'fsg');
% comp_laptime = [];
% ind = 0;
% comp_cars = [];
% cars_comp = {};
% cars_no = 0;
% energy = [];
% mass_driver = 80;%kg
% 
% %par = parameters;
% %Erstelle 5 Fahrzeuge wo jeweils 2 vor und nach dem aktuellen Parameterfile
% %befindent jeweil mit einer abhängigkeit von 180 Wh/kg und 10 % abstand
% 
% for i = linspace(8,12,comp_steps)
%     ind = ind+1;
%     cars_no = ind;
%     new_akku_size = ref_akku_size * (10/i); %ref_akku_size is negative, 5% step
%     par.Battery.kapa = -new_akku_size;
%     new_Mass_car = (-new_akku_size+ref_akku_size)/energydichte + ref_masse;
%     par.Mass_car = new_Mass_car;
%     par.Mass_driver = mass_driver;
%     par.Mass = new_Mass_car+mass_driver;
% 
%     %interpolate new speedlimit
%     [ind_nearest2, ~] = dsearchn([xi2(:) yi2(:)], [new_akku_size new_Mass_car]);
%     new_speed_limit = zi2(ind_nearest2);
%     par.PowerTrain.max_velocity = new_speed_limit;
% 
%     par.fuel_type = 'e85';
%     cars_comp{ind} = par;
%     car = contestant(sprintf('Car No.: %d',cars_no),cars_comp{ind});
%     comp = comp.addCompetitor(car);
%     write_log(sprintf('Car No.: %d was added to the competition',...
%        cars_no));
% end
% write_log(sprintf('All cars where successfully added to the competition.'));
% 
% comp_points_cars = [];
% 
% write_log(sprintf('Starting simulation of competition.'));
% comp = comp.calculateEndurance();
% comp = comp.calculateAutoX();
% comp = comp.calculateSkidPad();
% comp = comp.calculateEfficiencyE();
% comp = comp.calculateAccel();
% write_log(sprintf('Finished competition simulation.'));
% 
% % showPoints rechnet total points
% figure();
% comp = comp.showPoints();
% saveFig('concept_comparison_competition_FSG');
% figure();
% comp.showEnergyConsumed();
% saveFig('concept_comparison_competition_energy_consumption_FSG');
% 
% l = 0;
% while l < comp_steps  
%     l = l+1;
%     comp_points_cars(l,1) = comp.competitors(l,1).total_points;
%     comp_used_energy(l,1)= comp.competitors(l,1).energy_consumption;
%     comp_laptime(l,1) = comp.competitors(l,1).data.endurance.laptime;
% end

%%

% %% Plot Rundenzeit über Energie und Masse mit aktuellen Fahrzeug und Akkugeraden
% 
% figure();
% konturen2 = 62:1:73;
% [C, h] = contourf(-xi, yi, zi, konturen2, 'ShowText', 'on'); % Konturen mit Beschriftung
% % [C, h] = contourf(-xi, yi, zi, 'ShowText', 'on'); % Konturen mit Beschriftung
% clabel(C, h, 'FontName', 'Arial', 'FontSize', 16); % Schriftart ändern
% title(['Rundenzeit Endurance[s] Strecke: ', endurance], 'Interpreter', 'none');
% xlabel('Netto Akkugröße [kWh]');
% ylabel('Fahrzeugmasse [kg]');
% zlabel('laptime');
% xlim([4.5, 8.6]);
% ylim([145, 190]);
% hold on;
% 
% % Zeigen Sie die gefundenen Werte an
% fprintf('Für Masse %.2f kg und Akku-Größe %.2f kWh beträgt die interpolierte laptime %.2f Sekunden.\n', ref_masse, ref_akku_size, ref_laptime);
% 
% % Markiere aktuelles Auto
% legend_text = strrep(par.filename, '_', '.');
% h = scatter3(-ref_akku_size, ref_masse, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
% set(h, 'DisplayName', 'TANKIA 2024'); % Legendenname für den Punkt
% legend(h, 'Location', 'NorthEast');  % Legende im oberen rechten Eck anzeigen
% 
% % Erstelle die Akkugerade
% lower_akku_size = max(akku_size);  % da akku minus werte hat
% lower_masse = ref_masse-abs(ref_akku_size-lower_akku_size)/energydichte;    % Beispielwert
% [~, ind_nearest3] = min((mass - lower_masse).^2 + (akku_size - lower_akku_size).^2);
% lower_laptime = laptime(ind_nearest3);
% 
% upper_akku_size = min(akku_size);  % Beispielwert
% upper_masse = ref_masse+abs(ref_akku_size-upper_akku_size)/energydichte;    % Beispielwert
% [~, ind_nearest4] = min((mass - upper_masse).^2 + (akku_size - upper_akku_size).^2);
% upper_laptime = laptime(ind_nearest4);
% 
% % Zeichnen Sie eine gerade Linie zwischen den beiden Punkten
% f = plot3([-upper_akku_size, -lower_akku_size], [upper_masse, lower_masse], [upper_laptime, lower_laptime], 'k--', 'LineWidth', 2);
% set(f, 'DisplayName', 'Akkugerade');
% saveFig('Akkugröße_Rundenzeit_Masse_Akkugerade');
% 
% %% Plot Speedlimit
% 
% figure();
% zi3 = zi2 * 3.6; % Umrechnung in km/h
% konturen = 65:5:125;
% % [C, h] = contourf(-xi2, yi2, zi3, 'ShowText', 'on'); % Konturen mit Beschriftung
% [C, h] = contourf(-xi2, yi2, zi3, konturen, 'ShowText', 'on'); % Konturen mit Beschriftung
% clabel(C, h, 'FontName', 'Arial', 'FontSize', 16); % Schriftart ändern
% xlim([5, 8.5]);
% xlabel('Netto Akkugröße [kWh]');
% ylabel('Fahrzeuggewicht [kg]');
% zlabel('speedlimit [m/s]');
% title(['Geschwindigkeitslimit Endurance[km/h] Strecke: ', endurance], 'Interpreter', 'none');
% saveFig('Speedlimit');
% 
% %% Plot Rundenzeit über Energie und Masse mit aktuellen Fahrzeug und Akkugeraden und Bewerbspunkten
% 
% figure();
% konturen2 = 62:1:73;
% [C, h] = contourf(-xi, yi, zi, konturen2, 'ShowText', 'on'); % Konturen mit Beschriftung
% % [C, h] = contourf(-xi, yi, zi, 'ShowText', 'on'); % Konturen mit Beschriftung
% clabel(C, h, 'FontName', 'Arial', 'FontSize', 14); % Schriftart ändern
% 
% hold on;
% h = scatter3(-ref_akku_size, ref_masse, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
% set(h, 'DisplayName', 'TANKIA 2024'); 
% f = plot3([-upper_akku_size, -lower_akku_size], [upper_masse, lower_masse], [upper_laptime, lower_laptime], 'k--', 'LineWidth', 2);
% set(f, 'DisplayName', 'Energiedichte');
% 
% % Achsentitel in Schwarz
% title(['Rundenzeit Endurance[s] Strecke: ', endurance], 'Interpreter', 'none', 'Color', 'k');
% xlabel('Netto Akkugröße [kWh]', 'Color', 'k');
% ylabel('Fahrzeugmasse [kg]', 'Color', 'k');
% 
% yyaxis right;
% ax = gca; 
% ax.YColor = [0, 0, 0.6]; % Rechte y-Achse blau einfärben mit RGB-Wert
% k = plot3(-comp_used_energy, comp_points_cars, comp_laptime, 'o-', 'Color', [0, 0, 0.6], 'LineWidth', 2); % Linie blau einfärben mit RGB-Wert
% set(k, 'DisplayName', 'Bewerbpunkte');
% 
% ylim([600, 670]); % Achsenlimits setzen
% xlim([4.5, 8.6]);
% grid on;
% 
% ylabel('Dynamische Bewerbspunkte', 'Color', [0, 0, 0.6]);
% legend([h, f, k], {'TANKIA 2024', 'Akkugerade', 'Bewerbpunkte'}, 'Location', 'NorthEast');
% saveFig('Akkugröße_Rundenzeit_Masse_Akkugerade_Bewerbspunkte');
% 
% dummy = 'a';
% saveFig([inputname(3), '_mass_vs_ps_akku_size_eff_0', num2str(parameters.Engine.efficiency_entladen*100,2),comment]);

end