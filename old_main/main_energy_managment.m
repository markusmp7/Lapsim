%% Work from Christian Ablasser WIP
clc; clear all; close all;
% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%creating vehicle and track parameters
e_car = parameterfile2struct('PT21_AWD_Tankia24_noPG');
track1 = 'hockenheim_endurance';
track2 = 'fsa_2018';

%Targets accumulator optimizing
targets_soc = [100,20];
targets_akkutemp = [10,60];
distance = 22;

%% FSG Simulation
EMS1 = EnergyManagmentSystem(sim,e_car,track1,targets_soc,targets_akkutemp);
EMS1.initialise_parameters(distance);
EMS1.optimize_velocity(); 
EMS1.generate_table_soc(22);
EMS1.generate_table_soc_vlim();
%EMS1.optimize_power();
% %% FSA Simulation 
% EMS2 = EnergyManagmentSystem(sim,e_car,track2,targets_soc,targets_akkutemp);
% EMS2.initialise_parameters(distance);
% EMS2.optimize_velocity(); 

%% 3D Plot EMS Strat

n = 22;
x = ones(n*n,1);
y = ones(n*n,1);
z = ones(n*n,1);
y_soc = transp(EMS1.data.lookup_tables.soc);
x_dist = transp(EMS1.data.lookup_tables.distance);
data_soc = EMS1.data.lookup_tables.energy_vlim;
s = 1;

for u = 1:n
    v = 1;
    for v = 1:n
        x(s) = y_soc(v);
        y(s) = x_dist(u);
        z(s) = data_soc(v,u);
        s = s+1;
    end
end


scatter3(x,y,z,'filled');
title('Velocity Limit Lookup Table');
ylim([0,22]);
xlim([20,100]);
ylabel('Distance [km]');
xlabel('State of Charge Battery [%]');
zlabel('Velocity Limit Vehicle [km/h]');
