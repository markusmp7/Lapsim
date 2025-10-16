%% Aerodynamics related Simulations 
clc; 
close all;
clear all;
 % add required paths and set axis settings
run('matlab_settings');
sim = lapsim();

%% Aero Comparsion PT17 Tankia 2020 vs PT18 Tankia 2021
% AutoX 
PT18 = parameterfile2struct('ev_RWD_PT18');
PT18.PowerTrain.max_velocity = Inf;
PT17 = parameterfile2struct('ev_RWD_PT17');
PT17.PowerTrain.max_velocity = Inf;

lap1 = sim.simulate(PT18, 'hockenheim_endurance');
lap2 = sim.simulate(PT17, 'hockenheim_endurance');
lap3 = sim.simulate(PT18, 'fsa_2018');
lap4 = sim.simulate(PT17, 'fsa_2018');

targets_soc = [100,20];
targets_akkutemp = [10,60];
distance = 22;

E1 = EnergyManagmentSystem(sim,PT18,'hockenheim_endurance',targets_soc,targets_akkutemp);
E1.initialise_parameters(distance);
E1.optimize_velocity(); 

E2 = EnergyManagmentSystem(sim,PT17,'hockenheim_endurance',targets_soc,targets_akkutemp);
E2.initialise_parameters(distance);
E2.optimize_velocity(); 

E3 = EnergyManagmentSystem(sim,PT18,'fsa_2018',targets_soc,targets_akkutemp);
E3.initialise_parameters(distance);
E3.optimize_velocity(); 

E4 = EnergyManagmentSystem(sim,PT17,'fsa_2018',targets_soc,targets_akkutemp);
E4.initialise_parameters(distance);
E4.optimize_velocity(); 

%% DRS Analysis

%% Comparison

e_car = parameterfile2struct('ev_RWD_PT18');
targets_soc = [100,20];
targets_akkutemp = [10,60];
distance = 22;

% AutoX FSG 

% DRS off
e_car.PowerTrain.max_velocity = Inf;
e_car.Aero.drson = 0; 
lap = sim.simulate(e_car, 'hockenheim_endurance');
lap.displayname = ' PT18 AutoX DRS OFF';

% DRS on
e_car.Aero.drson = 1; 
lap1 = sim.simulate(e_car, 'hockenheim_endurance');
lap1.displayname = ' PT18 AutoX DRS ON';

% AutoX FSA

% DRS off
e_car.PowerTrain.max_velocity = Inf;
e_car.Aero.drson = 0; 
lap2 = sim.simulate(e_car, 'fsa_2018');
lap2.displayname = ' PT18 AutoX DRS OFF';

% DRS on
e_car.Aero.drson = 1; 
lap3 = sim.simulate(e_car, 'fsa_2018');
lap3.displayname = ' PT18 AutoX DRS ON';

% Endurance FSG 

%DRS off
e_car.Aero.drson = 0; 
E1 = EnergyManagmentSystem(sim,e_car,'hockenheim_endurance',targets_soc,targets_akkutemp);
E1.initialise_parameters(distance);
E1.optimize_velocity(); 

%DRS on
e_car.Aero.drson = 1; 
E2 = EnergyManagmentSystem(sim,e_car,'hockenheim_endurance',targets_soc,targets_akkutemp);
E2.initialise_parameters(distance);
E2.optimize_velocity(); 

% Endurance FSA 

%DRS off
e_car.Aero.drson = 0; 
E3 = EnergyManagmentSystem(sim,e_car,'fsa_2018',targets_soc,targets_akkutemp);
E3.initialise_parameters(distance);
E3.optimize_velocity(); 

%DRS on
e_car.Aero.drson = 1; 
E4 = EnergyManagmentSystem(sim,e_car,'fsa_2018',targets_soc,targets_akkutemp);
E4.initialise_parameters(distance);
E4.optimize_velocity(); 

%% DRS Track Plot FSG
e_car = parameterfile2struct('ev_RWD_PT18');
e_car.PowerTrain.max_velocity = Inf;
e_car.Aero.drson = 1; 

lap1 = sim.simulate(e_car,'hockenheim_endurance');
x = lap1.track.x;
y = lap1.track.y;

plot(x,y,'b','LineWidth',3);

hold on
u = length(lap1.track.x);
i = 1;
x_drs = lap1.track.x;
y_drs = lap1.track.y;

while i < u
   if lap1.drs_ind(i) == 0
       x_drs(i) = NaN;
       y_drs(i) = NaN; 
   end
    i = i+1;
end

plot(x_drs,y_drs,'r','LineWidth',3);
xlabel('X-Axis [m]');
ylabel('Y-Axis [m]');
grid on
grid minor
title('TANKIA 2021 DRS ANALYSIS FSG');
leg_text = {'DRS OFF','DRS ON'};        
legend(leg_text);
%% DRS Track Plot FSA 
e_car = parameterfile2struct('ev_RWD_PT18');
e_car.PowerTrain.max_velocity = Inf;
e_car.Aero.drson = 1; 

lap1 = sim.simulate(e_car,'fsa_2018');
x = lap1.track.x;
y = lap1.track.y;

plot(x,y,'b','LineWidth',3);

hold on
u = length(lap1.track.x);
i = 1;
x_drs = lap1.track.x;
y_drs = lap1.track.y;

while i < u
   if lap1.drs_ind(i) == 0
       x_drs(i) = NaN;
       y_drs(i) = NaN; 
   end
    i = i+1;
end

plot(x_drs,y_drs,'r','LineWidth',3);
xlabel('X-Axis [m]');
ylabel('Y-Axis [m]');
grid on
grid minor
title('TANKIA 2021 DRS ANALYSIS FSA');
leg_text = {'DRS OFF','DRS ON'};        
legend(leg_text);