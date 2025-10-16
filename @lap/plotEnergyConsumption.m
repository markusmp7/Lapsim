function [d,time_equal,power,recuperating,frq] = plotEnergyConsumption(obj)
time = obj.time;

d = obj.energy_consumption_data;
d.time = time;

figure();
c = plot(time,d.power_consuming,'red');
hold on;
r = plot(time,d.power_recuperating,'blue');

frq = 200;
time_equal = 0:1/frq:max(d.time);


power = interp1(d.time,d.power_consuming,time_equal);
recuperating = interp1(d.time,d.power_recuperating,time_equal);

power(isnan(power)) = 0;
recuperating(isnan(recuperating)) = 0;

cm = plot([time(1) time(end)], [mean(power) mean(power)],'--r');
rm = plot([time(1) time(end)], [mean(recuperating) mean(recuperating)],'--b');

ylabel('Power [kW]');
xlabel('Time [s]');
title(['Power Consumption and Recuperation ', obj.track.name]);
legend([c,r],{'Consumption','Recuperation'});

txt1 = ['Average Consumption Power: ', num2str(mean(d.power_consuming)), ' kW'];
txt2 = ['Average Recuperation Power: ', num2str(mean(d.power_recuperating)), ' kW'];

text(2, 130, txt1);
text(2, 140, txt2);
xlim([min(time) max(time)]);

ylim([-150 150]);

saveFig(['efficiency_', obj.vehicle.parameters_name,'_', obj.track.name]); %% change name
end