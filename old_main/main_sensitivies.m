clc; 
close all;
clear all;

% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%% V1
% create struct containing vehicle parameters

e_car = parameterfile2struct('PT22_AWD_Tankia25');

sim.plot2Dsens_grip(e_car,'fsa_2018');
sim.plot3Dsens_grip(e_car,'fsa_2018');