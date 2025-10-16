function [laps, laptimes, gear_ratios,best_gearratio,best_laptime] = getBestGearRatio(obj, parameters, sim_track)
e_car = parameters;

laps = [];
laptimes = [];
gear_ratios = [];
akku_size = [];

for i = 4:1:30
    e_car.PowerTrain.GearRatio = i;
    e_car.PowerTrain.inertia_red = e_car.inertia_tire+e_car.inertia_rim+e_car.PowerTrain.inertia_rotor*e_car.PowerTrain.GearRatio^2;
    e_car.PowerTrain.lambda_drivetrain = 1 + (4 - sum(e_car.PowerTrain.DrivenWheels))*(e_car.inertia_rim +e_car.inertia_tire)/(e_car.tire_radius^2*e_car.Mass)+(sum(e_car.PowerTrain.DrivenWheels))*((e_car.inertia_rim +e_car.inertia_tire)/(e_car.tire_radius^2*e_car.Mass)+(e_car.PowerTrain.inertia_red)/(e_car.tire_radius^2*e_car.Mass));
    gear_ratios = [gear_ratios; i];
    lap = obj.simulate(e_car,sim_track);
    laps = [laps; lap];
    laptimes = [laptimes; lap.laptime];
    akku_size = [akku_size; lap.energy_consumption_data.energy_total_needed_kwh];
end


%% results

% laptimes
figure();
plot(gear_ratios, laptimes,'-o');
xlabel('Gear Ratio');
ylabel('Lap Time');
grid on
grid minor
title(['Gear vs. Laptime - Track: ' sim_track],'Interpreter','none');
xlim([min(gear_ratios) max(gear_ratios)]);
saveFig(['laptimes_enginepower_' num2str(e_car.parameters_name) '_track_' sim_track]);


% velocity comparison
[best_laptime, ind] = min(laptimes);
best_gearratio = gear_ratios(ind);

figure();
hold on;
for i = ind-1:1:ind+1
    plot(laps(i).track.dist,laps(i).vel*3.6);
end
grid on
grid minor
xlabel('Dist [m]');
ylabel('Velocity [km/h]');

legende = num2str(gear_ratios(ind-1:1:ind+1));
legend(cellstr(legende));
title([' Track: ' sim_track],'Interpreter','none');
saveFig(['velocitycomp_enginepower_' num2str(e_car.parameters_name) '_track_' sim_track]);

% velocity comparison
[best_laptime, ind] = min(laptimes);
best_gearratio = gear_ratios(ind);

figure();
hold on;
plotted_laps = [3,5,7,9,11];
for i = 1:length(plotted_laps)
    plot(laps(i).track.dist,laps(plotted_laps(i)).vel*3.6);
end
grid on
grid minor
xlabel('Dist [m]');
ylabel('Velocity [km/h]');

legende = num2str(gear_ratios(plotted_laps));
legend(cellstr(legende));
title(['Track: ' sim_track],'Interpreter','none');
saveFig(['velocitycomp_random_gears_enginepower_' num2str(e_car.parameters_name) '_track_' sim_track]);

% akku size
figure();
plot(gear_ratios, akku_size,'-o');
xlabel('Gear Ratio');
ylabel('Akku Size [kWh]');
grid on
grid minor
title(['Gear vs. Akku Size - Track: ' sim_track],'Interpreter','none');
xlim([min(gear_ratios) max(gear_ratios)]);
saveFig(['akkusize_gear_enginepower_' num2str(e_car.parameters_name) '_track_' sim_track]);

end