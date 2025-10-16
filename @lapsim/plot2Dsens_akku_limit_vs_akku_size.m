function [lap] = plot2Dsens_akku_limit_vs_akku_size(obj,parameters,track)

par = parameters;

%power sensitivity 
par = parameters;
akku_limit = [];
laptime = [];
akku_size = [];
ind = 1;

llim = 20000;
ulim = 80000;

for i = linspace(llim,ulim,10)
    par.PowerTrain.akku_limit = i;
    lap(ind) = obj.simulate(par,track);
    akku_limit = [akku_limit; i];
    laptime = [laptime; lap(ind).laptime];
    akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
    ind = ind +1;
end

figure();
yyaxis left
plot(akku_limit,laptime);
xlabel('Akku Limit [kW]');
ylabel('Lap Time [s]');

yyaxis right
plot(akku_limit, -akku_size);
xlabel('Akku Limit [kW]');
ylabel('Akku Size [kWh]');

title([track, ' - Akku Size and Lap Time vs. Akku Limit']);
saveFig([parameters.parameters_name,'_' track, '_akku_limit_vs_laptime']);
end