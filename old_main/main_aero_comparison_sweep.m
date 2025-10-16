clc; clear all; close all;

% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();
warning('off','all')

%% simulate autocross FSG
autox_car = parameterfile2struct('PT21_AWD_Tankia24_noPG');
autox_car.PowerTrain.max_velocity = Inf;
sim.plot3Dsens_cL_cD(autox_car, 'hockenheim');
close all;
sim.plot3Dsens_cL_Mass(autox_car, 'hockenheim');


%% simulate autocross FSA
sim.plot3Dsens_cL_cD(autox_car, 'fsa_2018');
close all;
sim.plot3Dsens_cL_Mass(autox_car, 'fsa_2018');



%% Aero Steering

sim.plot2Dsens_steering_aero(autox_car,'fsa_2018');
