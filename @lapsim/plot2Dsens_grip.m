function [] = plot2Dsens_grip(obj,parameters,track)

par = parameters;
%% mechanical sensitivities
%grip sensitivity 
par = parameters;

mu = [];
mu_lat = [];
mu_long = [];

laptime = [];
laptime_long = [];
laptime_lat = [];

for i = linspace(1,2.5,15)
    par.mu_track = [i,i];
    lap = obj.simulate(par,track);
    mu = [mu; i];
    laptime = [laptime; lap.laptime];
end

for u = linspace(1,2.5,15)
    par.mu_track = [1.5,u];
    lap = obj.simulate(par,track);
    mu_lat = [mu_lat; u];
    laptime_lat = [laptime_lat; lap.laptime];
end

for v = linspace(1,2.5,15)
    par.mu_track = [v,1.5];
    lap = obj.simulate(par,track);
    mu_long = [mu_long; v];
    laptime_long = [laptime_long; lap.laptime];
end

figure();

subplot(3,1,1);
plot(mu,laptime);
grid minor;
title('Laptime grip sensitivity');
xlabel('mu of track longitudinal [/]');
ylabel('laptime [s]');

subplot(3,1,2);
plot(mu_long,laptime_long);
grid minor;
title('Laptime longitudinal grip sensitivity (Mu lateral = const.)');
xlabel('mu of track longitudinal [/]');
ylabel('laptime [s]');

subplot(3,1,3);
plot(mu_lat,laptime_lat);
grid minor;
title('Laptime lateral grip sensitivity (Mu longitudinal = const.)');
xlabel('mu of track lateral [/]');
ylabel('laptime [s]');

saveFig([track, '_grip_sensitiy_2D']);
end

