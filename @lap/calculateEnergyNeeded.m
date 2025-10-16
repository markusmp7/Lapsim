function energy_consumption_data = calculateEnergyNeeded(obj,n_laps,vehicle)
%% function returns the fuel consumed in liter
%% Auswertung
ax = obj.ax;
ay = obj.ay;
vel = obj.vel;
drs = obj.drs_ind;
dist = obj.track.dist;
time_seg = obj.track.u./obj.vel;
%% Checking EMS Mode

if vehicle.EMS == true
   energy_consumption_data = NaN; 
   write_log(sprintf('Energy Managment Mode is enabeld.'));
else

m = vehicle.Mass; %fahrzeugmasse
weight_dist = vehicle.WeightDistr;
brake_balance = vehicle.PowerTrain.brake_balance;
DrivenWheels = vehicle.PowerTrain.DrivenWheels;
akku_limit = vehicle.PowerTrain.akku_limit;
tire_radius = vehicle.tire_radius;
recu_on = vehicle.PowerTrain.akku_recuperating;
recu_ratio = vehicle.PowerTrain.recu_ratio;
lambda = vehicle.PowerTrain.lambda_drivetrain;
g = 9.81;
wheels = sum(DrivenWheels);
% fuel_energy_density = fuel.energy_density; % in kWh/l
faktor = 1/3600;   % Faktor von kJoule auf kWh mit 1 kWh = 3600 kJ

ind = ax>=0;

ax_bwd = ax(~ind); %backward accelerate = breaking
ax_fwd = ax(ind); %forward

% Vergabe von cL und cD Werte für DRS
Aero_cL = zeros(size(drs));
Aero_cD = zeros(size(drs));
Aero_A  = zeros(size(drs)); 

for i = 1:length(drs)
    if drs(i) == 0
        Aero_cL(i) = vehicle.Aero.cL;
        Aero_cD(i) = vehicle.Aero.cD;
        Aero_A(i)  = vehicle.Aero.FArea;     
    else 
        Aero_cL(i) = vehicle.Aero.cL_drson;
        Aero_cD(i) = vehicle.Aero.cD_drson;
        Aero_A(i)  = vehicle.Aero.FArea_drson;    
    end
end

%Brechnung Zeit Bremsen und Beschleunigen

FxAero = 0.5 *Aero_cD.*Aero_A.*1.2041 .*obj.vel.^2;
Fz = 0.5*Aero_cL.*Aero_A.*1.2041.*obj.vel.^2 + m*9.81;

% Rolling Force
FxRoll = 0.015*Fz;

F_fwd = zeros(length(vel),1);
F_bwd = zeros(length(vel),1);

F_fwd(ind) = ax_fwd*m*lambda+FxAero(ind)+FxRoll(ind);
F_bwd(~ind) = ax_bwd*m*lambda+FxAero(~ind)+FxRoll(~ind);


%% Bachelorarbeit Florian Roiser 25

[SR_an,SR_br,SA] = calculateTireSlipCenter(obj, vehicle); %SA in degree

obj.ay(isinf(obj.ay)) = 25;
obj.ay(isnan(obj.ay)) = 0;
Fy = vehicle.Mass.*obj.ay; %nur positive werte

eta_reifen_an = 1./(1./(1-SR_an)+abs((Fy./F_fwd).*sin(SA.*pi./180))); %mean(eta_reifen_an(eta_reifen_an ~= 0)) = 0,88
eta_reifen_br = 1./((1-SR_br)-abs((Fy./F_bwd).*sin(SA.*pi./180))); %mean(eta_reifen_br(eta_reifen_br ~= 0)) = 1.1913
eta_reifen_br(isinf(eta_reifen_br)) = 1;%Wenn Fx nähe null kommt(ausschließlich Luftwiderstand ist für die Verzögerung verantwortlich). kann eta_reifen_br negative, sehr große oder 
eta_reifen_br(isnan(eta_reifen_br)) = 1; %nan werden, in diesem momenten hat es wenig einfluss auf den Verbrauch, da die Antriebsleistung auch sehr gering ist

%%

% Wirkungsgrade
n_entladen = vehicle.PowerTrain.akku_efficiency_entladen*vehicle.PowerTrain.efficiency*vehicle.PowerTrain.inverter_efficiency; % wirkungsgrad entladen
n_laden = vehicle.PowerTrain.akku_efficiency_laden*vehicle.PowerTrain.efficiency.*vehicle.PowerTrain.inverter_efficiency; % wirkungsgrad laden

n_entladen = n_entladen.*eta_reifen_an; %mean(n_entladen(n_entladen ~= 0)) = 0,8231
n_laden = n_laden.*(1./eta_reifen_br); %mean(n_laden(n_laden ~= -inf)) = 0,707

d.energy_seg_consumed = zeros(length(vel),1);
d.energy_seg_recuperated = zeros(length(vel),1);
d.power_consuming = zeros(length(vel),1);
d.power_recuperating = zeros(length(vel),1);
d.power_total = zeros(length(vel),1);
d.zeit = zeros(length(vel),1);

%Braking Moments
BrakeFront =zeros(length(vel),1);
BrakeRear = zeros(length(vel),1);

BrakeFront(~ind) = ((ax_bwd*m+FxAero(~ind)+FxRoll(~ind))/(1+brake_balance))*tire_radius*0.5; %Bremsmoment in Nm
BrakeRear(~ind) = ((ax_bwd*m+FxAero(~ind)+FxRoll(~ind))*(brake_balance/(1+brake_balance)))*tire_radius*0.5; %Bremsmoment in Nm

% energy_seg_consumed(ind) = F_fwd(ind).*vel(ind).*time_seg(ind)./n_entladen;    %Kraft mal Geschwindigkeit * Zeit durch Wirkungsgrad
% energy_seg_recuperated(~ind) = F_bwd(~ind).*vel(~ind).*time_seg(~ind)/n_laden;

% energy_prog = cumsum(energy_seg);
d.power_consuming(ind) = -F_fwd(ind).*vel(ind)/1000./n_entladen(ind); %kW Power
d.power_consuming(d.power_consuming < -akku_limit/1000) = -akku_limit/1000;
d.power_recuperating(~ind) = -F_bwd(~ind).*vel(~ind)./1000.*n_laden(~ind)*recu_on; %kW Power

d.power_recuperating(~ind) = d.power_recuperating(~ind)*recu_ratio*(brake_balance*DrivenWheels(1) + (1-brake_balance)*DrivenWheels(3)); %Faktor Bremsanteil Hinzufügen

%Brechnung Zeit Rekuperation pro Runde
d.power_recuperating_01 = d.power_recuperating;
d.power_recuperating_01(d.power_recuperating_01 > 0) = 1;
d.time_recuperating = sum(time_seg .* d.power_recuperating_01);

d.energy_seg_consumed(ind) = d.power_consuming(ind).*time_seg(ind); %kJ Energy
d.energy_seg_recuperated(~ind) = d.power_recuperating(~ind).*time_seg(~ind); %kJ Energy

d.energy_tot_consumed_kwh_per_lap = sum(d.energy_seg_consumed)*faktor; % kJoule*faktor = kWh
d.energy_tot_recuperated_kwh_per_lap = sum(d.energy_seg_recuperated)*faktor;

d.energy_consumed_kwh = d.energy_tot_consumed_kwh_per_lap*n_laps;
d.energy_recuperated_kwh = d.energy_tot_recuperated_kwh_per_lap*n_laps;

d.energy_total_needed_kwh = d.energy_consumed_kwh + d.energy_recuperated_kwh;

%% froiser start
d.power_total = sum(d.power_consuming) + sum(d.power_recuperating);
d.zeit = sum(time_seg);
%battery
d.numbers_of_cells = vehicle.Battery.numbers_of_cells;
d.I2_per_cell = zeros(length(vel),1); %Verlustleistung = I^2*omega//ohne omega um besser zu vergleichen
d.cell_type = vehicle.Battery.cell_type;
d.nominal_energy = vehicle.Battery.kapa;%kWh
d.I2_per_cell(ind) = (((d.power_consuming(ind)*1000)/(3.6*d.numbers_of_cells)).*...\\
    ((d.power_consuming(ind)*1000)/(3.6*d.numbers_of_cells))); %I^2 Einheit [W/ohm] 
d.I2_Wh_per_cell = sum(d.I2_per_cell.*time_seg)*faktor*n_laps; %[Wh/ohm]
d.P_ohmic = d.I2_Wh_per_cell*vehicle.Battery.DCIR; %[Wh] ohmsche verluste
d.energy_consumed_SOC = -d.energy_consumed_kwh/d.nominal_energy; %in %
d.battery_deltaT = 36*d.P_ohmic/0.546418212;%frois´ische Erhitzungsmodell 
%siehe excel datei 2_30Q_S135P5_V2_ohmsche_Verlustrechnung, im grunde ein
%reines ohmsche Verlustmodell mit angepassten werte vom Prüfstand
d.power_consumging_per_cell = d.power_consuming/d.numbers_of_cells*1000; %W for testbench
d.power_recuperating_per_cell = d.power_recuperating/d.numbers_of_cells*1000;

for n=1:length(d.power_consuming)
    if d.power_consuming(n) ~= 0
        d.power_overall(n,1)=d.power_consuming(n)*1000;
    else
        d.power_overall(n,1)=d.power_recuperating(n)*1000;
    end
end

for n=1:length(d.power_consumging_per_cell)
    if d.power_consumging_per_cell(n) ~= 0
        d.power_per_cell(n,1)=d.power_consumging_per_cell(n);
    else
        d.power_per_cell(n,1)=d.power_recuperating_per_cell(n);
    end
end


d.power_consumging_Watt = d.power_consuming*1000; %W for testbench
d.total_time = sum(time_seg)*n_laps/3600;%[h]

%motor
d.torque_f = (F_fwd).*tire_radius./vehicle.PowerTrain.GearRatio./wheels;
d.M2_per_motor = (sum((d.torque_f.*d.torque_f).*time_seg))/d.zeit; %[(Nm)²] = Durchschnitt 
d.motor_deltaT = d.zeit*0.6*d.M2_per_motor/106;%0.6 K/sec siehe run_086 2020 Motorprüfstand
%% froiser end

d.braking_force_data.front = BrakeFront() ;
d.braking_force_data.rear = BrakeRear();
d.braking_force_data.time = d.zeit;

i = vehicle.PowerTrain.GearRatio;
ef_faktor = 1/vehicle.PowerTrain.efficiency;

d.motor_data.power_acel = abs(d.power_consuming(d.power_consuming<0)*ef_faktor);
d.motor_data.power_reku = abs(d.power_recuperating(d.power_recuperating>0)*ef_faktor); 
d.motor_data.power_avg_per_motor = (mean(mean(d.motor_data.power_acel)+mean(d.motor_data.power_reku)))*0.5*0.25;

% mittlere Drezahl Motoren
d.motor_data.nm = ((vel*60*i)/(2*pi*tire_radius));
d.motor_data.avg.nm = mean(d.motor_data.nm);
d.motor_data.torque = ((abs(ax)*m+FxAero()+FxRoll())*tire_radius)/12.3;
d.motor_data.torque_avg_per_motor = mean(d.motor_data.torque)*(1/wheels)*ef_faktor;

energy_consumption_data = d;
obj.energy_consumption_data = d.energy_total_needed_kwh;
end