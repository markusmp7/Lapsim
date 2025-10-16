function [tlap] = simulate(obj,parameters,track)
% check if track is loaded
if ~ischar(track)
    error('track must be a string');
end
if ~isfield(obj.tracks, track)
    write_log(['Track ', track, ' not loaded']);
    write_log('Loaded tracks: ');
    disp(fieldnames(obj.tracks));
    error('track not found');
end

tic;
write_log('Loading parameters and track',2);
%% load vehicle and track
obj.parameters = parameters;
obj.track = obj.tracks.(track);
tlap = lap();
% simulate DRS off
write_log('Simulating DRS off',2);

[vel_drs_off,ax_drs_off,ay_drs_off,BWD_drsoff,FWD_drsoff,velBWD_drs_off,velFWD_drs_off,raw4DYMD,wholeGGV] = obj.getVel();
vel = vel_drs_off;
if obj.parameters.Aero.drson == 1
    % simulate DRS on
    write_log('Simulating DRS on',2);
    obj.parameters.Aero.cL = obj.parameters.Aero.cL_drson;
    obj.parameters.Aero.cW = obj.parameters.Aero.cD_drson;
    obj.parameters.Aero.cD = obj.parameters.Aero.cD_drson;
    obj.parameters.Aero.FArea = obj.parameters.Aero.FArea_drson;
    obj.parameters.Aero.Distr = obj.parameters.Aero.Distr_drson;
    [vel_drs_on,ax_drs_on,ay_drs_on,BWD_drson,FWD_drson,velBWD_drs_on,velFWD_drs_on,raw4DYMD,wholeGGV] = obj.getVel();
      
    %compare DRS on and off
    [vel] = max(vel_drs_on,vel_drs_off);
end


%% save results
write_log('saving lap');
tlap.track = obj.track;
tlap.vel = vel;
tlap.ax = ax_drs_off;
tlap.ay = ay_drs_off;
tlap.velBWD = velBWD_drs_off;
tlap.velFWD = velFWD_drs_off;

tlap.GGV_BWD = BWD_drsoff;
tlap.GGV_FWD = FWD_drsoff;

if obj.parameters.Aero.drson == 1
    tlap.drs_ind = vel==vel_drs_on;
    tlap.ax(tlap.drs_ind) = ax_drs_on(tlap.drs_ind);
    tlap.ay(tlap.drs_ind) = ay_drs_on(tlap.drs_ind);
    tlap.vel(tlap.drs_ind) = vel_drs_on(tlap.drs_ind);
    tlap.velBWD(tlap.drs_ind) = velBWD_drs_off(tlap.drs_ind);
    tlap.velFWD(tlap.drs_ind) = velFWD_drs_off(tlap.drs_ind);
    
    
    
    tlap.ggV_drson.ax = [FWD_drson.ax; FWD_drson.ax; -BWD_drson.ax; -BWD_drson.ax];
    tlap.ggV_drson.ay = [FWD_drson.ay; -FWD_drson.ay; BWD_drson.ay; -BWD_drson.ay];
    tlap.ggV_drson.v = [FWD_drson.v; FWD_drson.v; BWD_drson.v; BWD_drson.v];
    
    tlap.ggV_drsoff.ax = [FWD_drsoff.ax; FWD_drsoff.ax; -BWD_drsoff.ax; -BWD_drsoff.ay];
    tlap.ggV_drsoff.ay = [FWD_drsoff.ay; -FWD_drsoff.ay; BWD_drsoff.ay; -BWD_drsoff.ay];
    tlap.ggV_drsoff.v = [FWD_drsoff.v; FWD_drsoff.v; BWD_drsoff.v; BWD_drsoff.v];
    
    tlap.GGV_BWD = BWD_drson;
    tlap.GGV_FWD = FWD_drson;

else
    tlap.drs_ind =zeros(length(vel),1); %DRS off cL and cD is constant 
end

% limit maximum velocity to powertrain energy parameters
% achtung: pfusch!!!
% pfusch start
write_log(sprintf('limiting maximum powertrain velocity to %.2f km/h',...
    parameters.PowerTrain.max_velocity*3.6), 2);
            
tlap.ax(tlap.vel>parameters.PowerTrain.max_velocity) = 0;
if obj.parameters.Aero.drson == 1
    tlap.drs_ind(tlap.vel>parameters.PowerTrain.max_velocity) = 1;
end
tlap.vel(tlap.vel>parameters.PowerTrain.max_velocity) = parameters.PowerTrain.max_velocity;
% pfusch ende

dist = obj.track.dist;
time_seg = obj.track.u./tlap.vel;
n_laps = 22000./dist(end);
write_log('calculating energy data');
tlap.energy_consumption_data = tlap.calculateEnergyNeeded(n_laps,parameters);
tlap.data.motor.rpm = tlap.energy_consumption_data.motor_data.nm;
rpm = tlap.data.motor.rpm;
tlap.data.tire.Fz = tlap.calculateFz(parameters);

tlap.data.motor.iron_loss = tlap.calculate_iron_loss(parameters,rpm);
tlap.data.motor.rotor_loss = tlap.calculate_rotor_loss(parameters,rpm);
tlap.data.motor.lap = tlap.calculate_motor_torque(parameters);

tlap.time_seg=time_seg;
tlap.time = cumsum(time_seg);

tlap.calctime = toc;
tlap.laptime = tlap.clc_laptime(tlap.vel);
tlap.maxax = max(tlap.ax);
tlap.ay(end-1) = 0;
tlap.ay(tlap.ay == inf) = 0;
tlap.maxay = max(tlap.ay);
tlap.maxvel = max(tlap.vel);
tlap.laptime_drs_off = tlap.clc_laptime(vel_drs_off)-tlap.laptime;
if obj.options.waitbar == '1'
    close(f);
end
tlap.raw4DYMD = raw4DYMD;
tlap.wholeGGV = wholeGGV;
tlap.vehicle = parameters;
tlap.displayname = parameters.parameters_name;
end