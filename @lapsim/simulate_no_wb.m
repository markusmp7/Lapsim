function [tlap] = simulate_no_wb(obj,parameters,track)
tic;
%% load vehicle and track
obj.parameters = parameters;
obj.track = track;
tlap = lap();
% simulate DRS off
[vel_drs_off,ax_drs_off,ay_drs_off,BWD_drsoff,FWD_drsoff,velBWD_drs_off,velFWD_drs_off] = obj.getVel();


% simulate DRS on
obj.parameters.Aero.cL = obj.parameters.Aero.cL_drson;
obj.parameters.Aero.cW = obj.parameters.Aero.cW_drson;
obj.parameters.Aero.FArea = obj.parameters.Aero.FArea_drson;
[vel_drs_on,ax_drs_on,ay_drs_on,BWD_drson,FWD_drson,velBWD_drs_on,velFWD_drs_on] = obj.getVel();



%compare DRS on and off
[vel] = max(vel_drs_on,vel_drs_off);


%% save results
tlap.track = track;
tlap.vel = vel;
tlap.ax = ax_drs_off;
tlap.ay = ay_drs_off;
tlap.velBWD = velBWD_drs_off;
tlap.velFWD = velFWD_drs_off;

tlap.drs_ind = vel==vel_drs_on;

tlap.ggV_drson.ax = [FWD_drson.ax; FWD_drson.ax; -BWD_drson.ax; -BWD_drson.ax];
tlap.ggV_drson.ay = [FWD_drson.ay; -FWD_drson.ay; BWD_drson.ay; -BWD_drson.ay];
tlap.ggV_drson.v = [FWD_drson.v; FWD_drson.v; BWD_drson.v; BWD_drson.v];

tlap.ggV_drsoff.ax = [FWD_drsoff.ax; FWD_drsoff.ax; -BWD_drsoff.ax; -BWD_drsoff.ay];
tlap.ggV_drsoff.ay = [FWD_drsoff.ay; -FWD_drsoff.ay; BWD_drsoff.ay; -BWD_drsoff.ay];
tlap.ggV_drsoff.v = [FWD_drsoff.v; FWD_drsoff.v; BWD_drsoff.v; BWD_drsoff.v];

tlap.calctime = toc;
tlap.laptime = obj.clc_laptime(vel);
tlap.laptime_drs_off = obj.clc_laptime(vel_drs_off)-tlap.laptime;
tlap.maxax = max(tlap.ax);
tlap.ay(end-1) = 0;
tlap.ay(tlap.ay == inf) = 0;
tlap.maxay = max(tlap.ay);
tlap.maxvel = max(tlap.vel);
end