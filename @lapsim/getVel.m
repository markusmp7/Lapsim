function [vel,ax,ay,BWD,FWD,velBWD,velFWD,data_4Dymd,wholeGGV] = getVel(obj)

%% limits and accuracy for GGV diagram, changed in lapsim.options parameter
vx_llim  = obj.options.vx_lim(1);
vx_ulim  = obj.options.vx_lim(2);
vx_steps = obj.options.vx_steps;

beta_llim  = obj.options.beta_lim(1);
beta_ulim  = obj.options.beta_lim(2);
beta_steps = obj.options.beta_steps;

delta_llim  = obj.options.delta_lim(1);
delta_ulim  = obj.options.delta_lim(2);
delta_steps = obj.options.delta_steps;

sr_llim  = obj.options.sr_lim(1);
sr_ulim  = obj.options.sr_lim(2);
sr_steps = obj.options.sr_steps;

%% creating GGV input and GGV Diagram
vx = linspace(vx_llim, vx_ulim, vx_steps);
beta = linspace(beta_llim, beta_ulim, beta_steps);
delta = linspace(delta_llim, delta_ulim, delta_steps);
SR = linspace(sr_llim, sr_ulim, sr_steps);

input = combvec(vx,beta,delta,SR)';

vehicle = VehicleMdl(obj.parameters);

data_4Dymd = vehicle.get4D_YMD(input);

[FWD,BWD,wholeGGV] = vehicle.getFWD_RWD_GGV(data_4Dymd); % to do: add option availabe which solver 

maxV = wholeGGV.get_maxV(obj.track.k);
obj.track = obj.track.find_local_v_min(maxV);
[velFWD,aFWD] = obj.intTrack(obj.track,FWD,maxV,'fwd','3d');
[velBWD,aBWD] = obj.intTrack(obj.track,BWD,maxV,'bwd','3d');
ax = aBWD.ax;
ax(velFWD<velBWD) = aFWD.ax(velFWD<velBWD);
ax(velFWD>velBWD) = -aBWD.ax(velFWD>velBWD);
ay = aBWD.ay;
ay(velFWD<velBWD) = aFWD.ay(velFWD<velBWD);
ay(velFWD>velBWD) = aBWD.ay(velFWD>velBWD);
vel = min(obj.intTrack(obj.track,FWD,maxV,'fwd','3d'),obj.intTrack(obj.track,BWD,maxV,'bwd','3d'));
end