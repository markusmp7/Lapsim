function [lap,data] = plotMovingAverage(obj,parameters,track,comment)



lap = obj.simulate(parameters,track);


%%
[d,time,power,recuperating,frq] = lap.plotEnergyConsumption();

%%
movp_lap = mean(power);
movr_lap = mean(recuperating);



movp_01_s = movmean(power,frq);
movr_01_s = movmean(recuperating,frq);
figure();
subplot(2,2,1);
plot(time,movp_01_s,'r');
hold on
plot(time,movr_01_s,'b');
title('One Second Move Mean');
xlabel('Time [s]');
ylabel('Power [kW]');
data(1,:) = [1,max(abs(movp_01_s)),max(movr_01_s)];

subplot(2,2,2);
movp_02_s = movmean(power,2*frq);
movr_02_s = movmean(recuperating,2*frq);

plot(time,movp_02_s,'r');
hold on
plot(time,movr_02_s,'b');
title('Two Seconds Move Mean');
xlabel('Time [s]');
ylabel('Power [kW]');
data(2,:) = [2,max(abs(movp_02_s)),max(movr_02_s)];

subplot(2,2,3);
movp_05_s = movmean(power,5*frq);
movr_05_s = movmean(recuperating,5*frq);

plot(time,movp_05_s,'r');
hold on
plot(time,movr_05_s,'b');
title('Five Seconds Move Mean');
xlabel('Time [s]');
ylabel('Power [kW]');
data(3,:) = [5,max(abs(movp_05_s)),max(movr_05_s)];

subplot(2,2,4);
movp_10_s = movmean(power,10*frq);
movr_10_s = movmean(recuperating,10*frq);

plot(time,movp_10_s,'r');
hold on
plot(time,movr_10_s,'b');
title('10 Seconds Move Mean');
xlabel('Time [s]');
ylabel('Power [kW]');
% sgtitle(lap.track.name);
saveFig(['moving_averages_',parameters.parameters_name,'_', track.name]);
data(4,:) = [10,max(abs(movp_10_s)),max(movr_10_s)];

data(5,:) = [30,max(abs(movmean(power,30*frq))),max(movmean(recuperating,30*frq))];

data(6,:) = [74,abs(movp_lap),movr_lap];

figure()
plot(data(:,1),data(:,2));
hold on
plot(data(:,1),data(:,3));
xlabel('Time Window [s]');
ylabel('Power [kW]');
legend('Power Output','Power Recuperating');
title([lap.track.name,comment]);
saveFig(['moving_averages_stuetzpunkte_',parameters.parameters_name,'_', track.name,comment]);
end