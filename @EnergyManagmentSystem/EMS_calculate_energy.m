function energy_data = EMS_calculate_energy(obj,lap)
%EMS_CALCULATE_ENERGY Summary of this function goes here
%% Auswertung
vehicle = lap.vehicle; 
ax = lap.ax;
vel = lap.vel;
drs = lap.drs_ind;
dist = lap.track.dist;
time_seg = lap.track.u./lap.vel;

m = vehicle.Mass; %fahrzeugmasse
brake_balance = vehicle.PowerTrain.brake_balance;
DrivenWheels = vehicle.PowerTrain.DrivenWheels;
n_entladen = vehicle.PowerTrain.akku_efficiency_entladen*vehicle.PowerTrain.efficiency*vehicle.PowerTrain.inverter_efficiency; % wirkungsgrad entladen
n_laden = vehicle.PowerTrain.akku_efficiency_laden*vehicle.PowerTrain.efficiency.*vehicle.PowerTrain.inverter_efficiency; % wirkungsgrad laden
akku_limit = vehicle.PowerTrain.akku_limit;
tire_radius = vehicle.tire_radius;
recu_on = vehicle.PowerTrain.akku_recuperating;
recu_ratio = vehicle.PowerTrain.recu_ratio;
lambda = vehicle.PowerTrain.lambda_drivetrain;
faktor = 1/3600;   % Faktor von kJoule auf kWh mit 1 kWh = 3600 kJ

ind = ax>=0;

ax_bwd = ax(~ind); %backward braking accels
ax_fwd = ax(ind); %forward accel drivetrain

% Vergabe von cL und cD Werte für DRS
Aero_cL= drs;
Aero_cD = drs;
Aero_A = drs;  

for i = 1:length(drs)
    if drs(i) == 0
        Aero_cL(i) = vehicle.Aero.cL;
        Aero_cD(i) = vehicle.Aero.cD;
        Aero_A(i) = vehicle.Aero.FArea;     
    else 
        Aero_cL(i)= vehicle.Aero.cL_drson;
        Aero_cD(i)= vehicle.Aero.cD_drson;
        Aero_A(i)= vehicle.Aero.FArea_drson;    
    end   
    i = i+1;
end

%Brechnung Zeit Bremsen und Beschleunigen

FxAero = 0.5 *Aero_cD.*Aero_A.*1.2041 .*vel.^2;
Fz = 0.5*Aero_cL.*Aero_A.*1.2041.*vel.^2 + m*9.81;
%Rolling Force
FxRoll = 0.015*Fz;

F_fwd = zeros(length(vel),1);
F_bwd = zeros(length(vel),1);

F_fwd(ind) = ax_fwd*m*lambda+FxAero(ind)+FxRoll(ind);
F_bwd(~ind) = ax_bwd*m*lambda+FxAero(~ind)+FxRoll(~ind);

d.energy_seg_consumed = zeros(length(vel),1);
d.energy_seg_recuperated = zeros(length(vel),1);
d.power_consuming = zeros(length(vel),1);
d.power_recuperating = zeros(length(vel),1);
d.power_total = zeros(length(vel),1);
d.zeit = zeros(length(vel),1);

d.power_consuming(ind) = -F_fwd(ind).*vel(ind)/1000./n_entladen; %kW Power
d.power_consuming(d.power_consuming < -akku_limit/1000) = -akku_limit/1000;
d.power_recuperating(~ind) = -F_bwd(~ind).*vel(~ind)./1000.*n_laden*recu_on; %kW Power
d.power_total(ind) = d.power_consuming(ind);
d.power_total(~ind) = d.power_recuperating(~ind);

d.power_recuperating(~ind) = d.power_recuperating(~ind)*recu_ratio*(brake_balance*DrivenWheels(1) + (1-brake_balance)*DrivenWheels(3)); %Faktor Bremsanteil Hinzufügen

%Brechnung Zeit Rekuperation pro Runde
d.power_recuperating_01 = d.power_recuperating;
d.power_recuperating_01(d.power_recuperating_01 > 0) = 1;
d.time_recuperating = sum(time_seg .* d.power_recuperating_01);


d.energy_seg_consumed(ind) = d.power_consuming(ind).*time_seg(ind); %kJ Energy
d.energy_seg_recuperated(~ind) = d.power_recuperating(~ind).*time_seg(~ind); %kJ Energy

d.energy_tot_consumed_kwh_per_lap = sum(d.energy_seg_consumed)*faktor; % kJoule*faktor = kWh
d.energy_tot_recuperated_kwh_per_lap = sum(d.energy_seg_recuperated)*faktor;

d.energy_total_lap_kwh = d.energy_tot_consumed_kwh_per_lap +d.energy_tot_recuperated_kwh_per_lap;

energy_data= d;
lap.energy_consumption_data = energy_data; 

end

