%%main_Car_Setup
clc; 
close all;
clear all;

% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%% Weight Distribution


e_car = parameterfile2struct('ev_4WD_PT19');
Weight_Distr_laptime=sim.getBestWeightDistr(e_car);



%% Gear Ratio old


e_car = parameterfile2struct('ev_RWD_PT18_FSO');
sim_track='fsa';
Gear_Ratio_laptime=sim.getBestGearRatio(e_car,sim_track);



%% Gear Ratio new

e_car = parameterfile2struct('ev_RWD_PT18_FSO');
Gear_Ratio_laptime=sim.getGearRatio_new(e_car);

%% Aero Distribution
e_car = parameterfile2struct('ev_4WD_PT19');
Aero_Distr_laptime=sim.getBestAeroDistr(e_car);


%% Basics
e_car = parameterfile2struct('ev_4WD_PT19_FSO');
track='fsa';

Basic_values_Mass=sim.getBasics_Mass(e_car,track);
Basic_values_InertiaZ = sim.getBasics_InertiaZ(e_car,track);
Basic_values_CogZ = sim.getBasics_CogZ(e_car,track);

%% Collective

e_car = parameterfile2struct('ev_4WD_PT19');
track=['hockenheim']; 

Load_Collective=sim.getloadcollective(e_car,track);
