function fuel_consumption = calculateFuelNeeded(obj,lap,n_laps,vehicle,fuel_type)
%% function returns the fuel consumed in liter
%% Auswertung
ax = lap.ax;
vel = lap.vel;
lap.track = lap.track.updatedist();
dist = lap.track.dist;
time_seg = lap.track.u./lap.vel;
time = cumsum(time_seg);

%% fuel consumption

m = vehicle.Mass; %fahrzeugmasse
n = vehicle.Engine.efficiency; % wirkungsgrad
% e85 = 7.63; % kWh/l Energiedichte von e85 laut http://www.buerger-fuer-technik.de/2015/2015-Q2/2015-04-20-treibstoffe-antriebssystemen.pdf

switch fuel_type
    case 'e85'
        fuel_energy_density = 7.63;
end

% fuel_energy_density = fuel.energy_density; % in kWh/l
faktor = 1/3600000;   % Faktor von Joule auf kWh mit 1 kWh = 3600000 J

ax(ax<0) = 0;

FxAero = 0.5 * vehicle.Aero.cD * 1.2041 .*lap.vel.^2;
Fz = 0.5*vehicle.Aero.cL*1.2041.*lap.vel.^2 + m*9.81;

% Rolling Force
FxRoll = 4*0.015*Fz;

F = ax*m+FxAero+FxRoll;

energy_seg = F.*vel.*time_seg/n;    %Kraft mal Geschwindigkeit * Zeit durch Wirkungsgrad
energy_prog = cumsum(energy_seg);
energy_tot = sum(energy_seg); % Joule
energy_tot_kwh = energy_tot*faktor;

liter = energy_tot_kwh/fuel_energy_density; %liter per lap
fuel_consumption = liter*n_laps; % liter per lap multiplied by the number of laps
% disp(['Fuel Consumption: ' num2str(liter) ' Liter'])
end