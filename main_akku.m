%% Electric Akku related Simulations 
clc; 
close all;
clear all;
 % add required paths and set axis settings
run('matlab_settings');
sim = lapsim();
%% Gear Ratio Simulations

e_car = parameterfile2struct('PT21_AWD_Tankia24_noPG');

% sim.plot3Dsens_cl_energy(e_car,'hockenheim_endurance','topspeed_limited');
sim.plot3Dsens_cL_cD_V3(e_car,'hockenheim_endurance');
% sim.plot3Dsens_cL_DRS_cD_DRS(e_car,'hockenheim_endurance');
% sim.plot3Dsens_mass_energy(e_car,'hockenheim_endurance','hockenheim','topspeed_limited');
% sim.plot3Dsens_mass_energy(e_car,'fseast21_endurance','fseast21_autox','topspeed_limited');
% sim.plot3Dsens_mass_energy(e_car,'fsa','fsa','topspeed_limited');
% sim.plot3Dsens_mass_energy(e_car,'fsaa21_endurance','fsaa21_autox','topspeed_limited');
% sim.plot3Dsens_cdA_energy(e_car,'hockenheim_endurance');

% sim.plot3Defficiency(e_car,'hockenheim');