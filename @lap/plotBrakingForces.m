function [outputArg1] = plotBrakingForces(obj)
%PLOTBRAKING_FORCES Summary of this function goes here
%   Detailed explanation goes here
outputArg1 = 1;

time = obj.energy_consumption_data.braking_force_data.time;

d = obj.energy_consumption_data.braking_force_data;
d.time = time;

figure();
subplot(2,1,1)

c = plot(time,d.rear*(-1),'red');
ylabel('Brake Moment [Nm]');
xlabel('Time [s]');
title(['Brake Moment Rear ', obj.track.name]);
xlim([min(time) max(time)]);
ylim([0 max((-1)*d.front)]);

subplot(2,1,2)
r = plot(time,d.front*(-1),'blue');
ylabel('Brake Moment [Nm]');
xlabel('Time [s]');
title(['Brake Moment Front ', obj.track.name]);
xlim([min(time) max(time)]);
ylim([0 max((-1)*d.front)]);

saveFig(['Brake_Moments_', obj.vehicle.parameters_name,'_', obj.track.name]);

end

