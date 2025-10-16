function [] = plot2Dsens(obj,parameters,track)

par = parameters;
%% mechanical sensitivities
%grip sensitivity 
par = parameters;
mu = [];
laptime = [];
for i = linspace(1,3,10)
    par.mu_track = [i,i];
    lap = obj.simulate(par,track);
    mu = [mu; i];
    laptime = [laptime; lap.laptime];
end
figure();
subplot(2,2,1);
plot(mu,laptime);
xlabel('mu of track [/]');
ylabel('laptime [s]');



%mass sensitivity 
par = parameters;
mass = [];
laptime = [];
for i = linspace(200,300,10)
    par.Mass = i;
    lap = obj.simulate(par,track);
    mass = [mass; i];
    laptime = [laptime; lap.laptime];
end

subplot(2,2,2);
mass = mass - 80;
plot(mass,laptime);
xlabel('car mass [kg] w/o driver weight (80kg)');
ylabel('laptime [s]');


%power sensitivity 
par = parameters;
power = [];
laptime = [];
for i = linspace(55,75,10)
    par.engine_power = i;
    lap = obj.simulate(par,track);
    power = [power; i];
    laptime = [laptime; lap.laptime];
end

subplot(2,2,3);
plot(power,laptime);
xlabel('power [ps]');
ylabel('laptime [s]');


%center of gravity sensitivity
cog = [];
laptime = [];
for i = linspace(0.2,0.4,10)
    par.hB0 = i;
    lap = obj.simulate(par,track);
    cog = [cog; i];
    laptime = [laptime; lap.laptime];
end
subplot(2,2,4);
plot(cog,laptime);
xlabel('Center of Gravity Height [m]');
ylabel('laptime [s]');