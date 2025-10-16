clc; 
close all;
clear all;
%%
% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%% V1
% create struct containing vehicle parameters



e_car = parameterfile2struct('PT21_AWD_Tankia24_noPG');
% e_car.Aero.drson = 0;
e_car.PowerTrain.max_velocity = inf/3.6;
e_car.Mass = 140+80;
e_car.Mass_car = 140;
% e_car.Aero.cL = 5.5;
% e_car.Aero.cD = 1.3;
% e_car.Mass_car = 145;
% e_car.Aero.FArea = 1;
% e_car.Aero.FArea_drson = 1;


% create struct containing vehicle parameters
lap = sim.simulate(e_car, 'hockenheim_endurance');
lap.displayname = 'car1';
%% V2
% % create struct containing vehicle parameters
e_car2 = parameterfile2struct('PT21_AWD_Tankia24_noPG');
e_car2.PowerTrain.max_velocity = inf/3.6;
e_car2.Mass = 130+80;
e_car2.Mass_car = 130;
% e_car2.Aero.cD = 2.2;
% e_car2.Aero.drson = 1.258;
% e_car2.Aero.FArea = 1;
% e_car2.Aero.drson = 0;
% e_car2.PowerTrain.akku_limit= 50000;

% create struct containing vehicle parameters
lap2 = sim.simulate(e_car2, 'hockenheim_endurance');
lap2.displayname = 'car2';

%% V3
% e_car3 = parameterfile2struct('PT21_AWD_Tankia24_noPG');
% e_car3.PowerTrain.max_velocity = 78/3.6;
% % create struct containing vehicle parameters
% lap3 = sim.simulate(e_car3, 'fsaa21_endurance');
% lap3.displayname = 'speed_limit';

%% plot lap results
plot_handles = lap.plotresults();
lap2.plotresults(plot_handles);
lap3.plotresults(plot_handles);


% 
% plot_handle = lap.plotGGV_2D('blue');
% lap2.plotGGV_2D('red',plot_handle);
% lap3.plotGGV_2D('yellow', plot_handle);