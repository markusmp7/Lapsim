clc; 
close all;
clear all;
%%
% add required paths and set axis settings
run('matlab_settings');
sim = lapsim();

% edit:
e_car = parameterfile2struct('ev_4WD_PT21_froiser_final');
e_car.Mass = 140+80;

ziel_verbrauch = 5.5; %kWh

%calculate
v_opt = sim.optimize_vel(e_car,'hockenheim_endurance',ziel_verbrauch);
msgbox(['Das Geschweindigkeitslimit ist: ' num2str(v_opt) ' bei einem Nettoverbrauch von ' num2str(ziel_verbrauch) 'kWh']);

e_car2 = parameterfile2struct('ev_4WD_PT21_froiser_final');
e_car2.Mass = 130+80;

ziel_verbrauch2 = 4.4; %kWh
toleranz = 0.0025; %kWh

%calculate
v_opt2 = sim.optimize_vel(e_car2,'hockenheim_endurance',ziel_verbrauch2);