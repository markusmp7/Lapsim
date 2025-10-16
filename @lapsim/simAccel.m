function [tlap] = objAccel(obj,parameters)
tic
% create skidpad
vx_llim  = obj.options.vx_lim(1);
vx_ulim  = obj.options.vx_lim(2);
vx_steps = obj.options.vx_steps;

beta_llim  = -0.1;
beta_ulim  = -0.1;
beta_steps = 3;

delta_llim  = -0.1;
delta_ulim  = 0.1;
delta_steps = 3;

sr_llim  = obj.options.sr_lim(1);
sr_ulim  = obj.options.sr_lim(2);
sr_steps = obj.options.sr_steps;

%% creating GGV input and GGV Diagram
vx = linspace(vx_llim, vx_ulim, vx_steps);
beta = linspace(beta_llim, beta_ulim, beta_steps);
delta = linspace(delta_llim, delta_ulim, delta_steps);
SR = linspace(sr_llim, sr_ulim, sr_steps);

input = combvec(vx,beta,delta,SR)';

parameters.cD = parameters.Aero.cD_drson;
vehicle = VehicleMdl(parameters);

data_4Dymd = vehicle.get4D_YMD(input);

[FWD,BWD,wholeGGV] = vehicle.getFWD_RWD_GGV(data_4Dymd);

%%
s = linspace(0,75,10000);
s = s';
[v,a] = obj.intTrack_straight(s,FWD);

tlap = lap();
tlap.s = s;
tlap.ax = a.ax;
tlap.ay = a.ay;
tlap.vel = v;
tlap.calctime = toc;
tlap.laptime = sum(gradient(s)./v);
tlap.maxax = max(tlap.ax);
tlap.maxvel = max(tlap.vel);

tlap.raw4DYMD = data_4Dymd;
tlap.wholeGGV = FWD;


end