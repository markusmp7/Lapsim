clc; 
close all;
clear all;

% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%% Simulate lap
% create struct containing vehicle parameters
e_car = parameterfile2struct('ev_RWD_PT18');
e_car.EMS = false; 
e_car.PowerTrain.max_velocity = Inf;
% create struct containing vehicle parameters
e_car.Aero.drson = 0;
lap = sim.simulate(e_car, 'hockenheim_endurance');
e_car.Aero.drson = 1;
lap2 = sim.simulate(e_car, 'hockenheim_endurance');

accel = sim.simAccel(e_car),;

plot_handle = lap.plotGGV_2D('blue');

plot_handle = lap2.plotGGV_2D('red');

ay_lap = lap.ay;
v_lap = lap.vel;
r_lap = (v_lap.^2)./ay_lap;
r_lap(r_lap==Inf) = NaN;
i = 1;
corner_aero = zeros(length(v_lap),2);
while i < length(v_lap)
    if r_lap(i) <= 100    
    corner_aero(i,1) = v_lap(i);
    corner_aero(i,2) = r_lap(i);
   
    else
    corner_aero(i,1) = NaN;
    corner_aero(i,2) = NaN;
    end
    i = i+1;
end

v_mean = mean(corner_aero(:,1),'omitnan')
r_mean = mean(corner_aero(:,2),'omitnan')
