%% Electric Powertrain related Simulations 
clc; 
close all;
clear all;
 % add required paths and set axis settings
run('matlab_settings');
sim = lapsim();
%% Gear Ratio Simulations

e_car = parameterfile2struct('ev_RWD_PT18');
e_car.PowerTrain.max_velocity = Inf;

Gear_Ratio_fsg = sim.getBestGearRatio(e_car,'hockenheim_endurance');
Gear_Ratio_fsa = sim.getBestGearRatio(e_car,'fsa_2018');
Gear_Ratio_laptime=sim.getBestGearRatio_new(e_car);

%%
% iterations = 60;
% gear_ratio = linspace(10,15,iterations);
% laptimes = zeros(1,iterations);
% laptimes1 = zeros(1,iterations);
% 
% %% FSG AutoX Gear Ratio
% i = 1;
% while i < iterations+1
%     
%     e_car.PowerTrain.GearRatio = gear_ratio(i);
%     lap = sim.simulate(e_car, 'hockenheim_endurance');
%     laptimes(i) = lap.laptime;
%     i = i+1;
%     
% end
% 
% 
% %% FSA AutoX Gear Ratio
% 
% i = 1;
% 
% while i < iterations+1
%     
%     e_car.PowerTrain.GearRatio = gear_ratio(i);
%     lap = sim.simulate(e_car, 'fsa_2018');
%     laptimes1(i) = lap.laptime;
%     i = i+1;
%     
% end
% 
% %%
% 
% %f =fit(gear_ratio,laptimes);
% plot(gear_ratio,laptimes);
% ylim([min(laptimes)-2 max(laptimes)+2]);
% title 'FSG AutoX Gear Ratio PT18';
% xlabel 'Gear Ratio [-]'
% ylabel 'Laptime [sec.]'
% %%
% 
% %f1 =fit(gear_ratio,laptimes1);
% plot(gear_ratio,laptimes1);
% ylim([min(laptimes1)-2 max(laptimes1)+2]);
% title 'FSA AutoX Gear Ratio PT18';
% xlabel 'Gear Ratio [-]'
% ylabel 'Laptime [sec.]'
% 
% %% Endurance Gear Ratio Simulation
% clc; clear all; close all;
% % add required paths and set axis settings
% run('matlab_settings');
% 
% % initialize lapsim object 
% sim = lapsim();
% 
% %creating vehicle and track parameters
% e_car = parameterfile2struct('ev_RWD_PT18');
% track1 = 'hockenheim_endurance';
% track2 = 'fsa_2018';
% 
% %Targets accumulator optimizing
% targets_soc = [100,30];
% targets_akkutemp = [10,60];
% distance = 22;
% 
% iterations = 60;
% gear_ratio = linspace(10,15,iterations);
% laptimes = zeros(1,iterations);
% laptimes1 = zeros(1,iterations);
% 
% e_car.EMS = true; 
% %% FSG Endurance Gear Ratio Simulation
% EMS1 = EnergyManagmentSystem(sim,e_car,track1,targets_soc,targets_akkutemp);
% EMS1.initialise_parameters(distance);
% i = 1;
% 
% while i < iterations+1
%     
%     EMS1.vehicle.PowerTrain.GearRatio = gear_ratio(i);
%     EMS1.optimize_velocity(); 
%     laptimes(i) = EMS1.data.simulation.final.laptime;
%     i = i+1;
%     
% end
% 
% 
% 
% %% FSA Endurance Gear Ratio Simulation
% EMS2 = EnergyManagmentSystem(sim,e_car,track2,targets_soc,targets_akkutemp);
% EMS2.initialise_parameters(distance);
% i = 1;
% 
% while i < iterations+1
%     
%     EMS2.vehicle.PowerTrain.GearRatio = gear_ratio(i);
%     EMS2.optimize_velocity(); 
%     laptimes1(i) = EMS2.data.simulation.final.laptime;
%     i = i+1;
%     
% end
% 
% plot(gear_ratio,laptimes);
% ylim([min(laptimes)-2 max(laptimes)+2]);
% title 'FSG Endurance Gear Ratio PT18';
% xlabel 'Gear Ratio [-]'
% ylabel 'Laptime [sec.]'
% 
% 
% plot(gear_ratio,laptimes1);
% ylim([min(laptimes1)-2 max(laptimes1)+2]);
% title 'FSA Endurance Gear Ratio PT18';
% xlabel 'Gear Ratio [-]'
% ylabel 'Laptime [sec.]'
% 
%  %% Velocity limited Laptime Simulation 
% 
% clc; 
% close all;
% clear all;
%  % add required paths and set axis settings
% run('matlab_settings');
% sim = lapsim();
% % initialize lapsim object 
% 
% %comp = competition('hockenheim_endurance',18,'hockenheim','fsg')
% e_car = parameterfile2struct('ev_RWD_PT18');
% e_car.EMS = false; 
% 
% iterations = 100;
% velocity_ratio = linspace(20,80,iterations);
% laptimes = zeros(1,iterations);
% energy_consumption = zeros(1,iterations);
% average_power = zeros(1,iterations);
% laptimes1 = zeros(1,iterations);
% energy_consumption1 = zeros(1,iterations);
% average_power1 = zeros(1,iterations);
% 
% %% FSG Endurance Velocity Limit 
% i = 1;
% 
% while i < iterations+1
%     
%     e_car.PowerTrain.max_velocity = velocity_ratio(i)/3.6;
%     lap = sim.simulate(e_car, 'hockenheim_endurance');
%     laptimes(i) = lap.laptime;
%     energy_consumption(i) = lap.energy_consumption_data.energy_tot_consumed_kwh_per_lap;
%     average_power(i) = abs(mean(lap.energy_consumption_data.power_consuming));
%     i = i+1;
%     
% end
% %% FSA Endurance Velocity Limit 
% i = 1;
% 
% while i < iterations+1
%     
%     e_car.PowerTrain.max_velocity = velocity_ratio(i)/3.6;
%     lap = sim.simulate(e_car, 'fsa_2018');
%     laptimes1(i) = lap.laptime;
%     energy_consumption1(i) = lap.energy_consumption_data.energy_tot_consumed_kwh_per_lap;
%     average_power1(i) = abs(mean(lap.energy_consumption_data.power_consuming));
%     i = i+1;
%     
% end 
% 
% %% Power limited Laptime simulation 
% 
% e_car.EMS = false;
% e_car.PowerTrain.max_velocity = Inf;
% iterations = 100;
% power_ratio = linspace(5000,70000,iterations);
% 
% laptimes2 = zeros(1,iterations);
% energy_consumption2 = zeros(1,iterations);
% 
% laptimes3 = zeros(1,iterations);
% energy_consumption3 = zeros(1,iterations);
% 
% average_power2 = zeros(1,iterations);
% average_power3 = zeros(1,iterations);
% 
% i = 1;
% while i < iterations+1
%     
%     e_car.PowerTrain.akku_limit = power_ratio(i);
%     lap = sim.simulate(e_car, 'hockenheim_endurance');
%     laptimes2(i) = lap.laptime;
%     energy_consumption2(i) = lap.energy_consumption_data.energy_tot_consumed_kwh_per_lap;
%     average_power2(i) = abs(mean(lap.energy_consumption_data.power_consuming));
%     i = i+1;
%     
% end 
% 
% i = 1;
% 
% while i < iterations+1
%     
%     e_car.PowerTrain.akku_limit = power_ratio(i);
%     lap = sim.simulate(e_car, 'fsa_2018');
%     laptimes3(i) = lap.laptime;
%     energy_consumption3(i) = lap.energy_consumption_data.energy_tot_consumed_kwh_per_lap;
%     average_power3(i) = abs(mean(lap.energy_consumption_data.power_consuming));
%     i = i+1;
%     
% end                                                               
% 
% %% Velocity limited
% 
% plot(velocity_ratio,laptimes);
% ylim([min(laptimes)-2 max(laptimes)+2]);
% title 'FSG Endurance Velocity Limit PT18';
% xlabel 'Velocity Limit [km/h]'
% ylabel 'Laptime [sec.]'
% 
% plot(velocity_ratio,laptimes1);
% ylim([min(laptimes1)-2 max(laptimes1)+2]);
% title 'FSA Endurance Velocity Limit PT18';
% xlabel 'Velocity Limit [km/h]'
% ylabel 'Laptime [sec.]'
% 
% 
% plot(velocity_ratio,abs(energy_consumption1));
% %ylim([0 0.8]);
% title 'FSA Endurance Velocity Limit PT18';
% xlabel 'Vehicle limit velocity [km/h]'
% ylabel 'Energy usage per lap [kWh]'
% 
% plot(velocity_ratio,abs(energy_consumption));
% ylim([0 0.6]);
% title 'FSG Endurance Velocity Limit PT18';
% xlabel 'Vehicle limit velocity [km/h]'
% ylabel 'Energy usage per lap [kWh]'
% %% Power limited 
% plot(power_ratio,laptimes2);
% ylim([min(laptimes2)-2 max(laptimes2)+2]);
% title 'FSG Endurance Power Limit PT18';
% xlabel 'Power Limit [kW]'
% ylabel 'Laptime [sec.]'
% 
% plot(power_ratio,laptimes1);
% ylim([min(laptimes3)-2 max(laptimes3)+2]);
% title 'FSA Endurance Power Limit PT18';
% xlabel 'Power Limit [kW]'
% ylabel 'Laptime [sec.]'
% 
% 
% plot(power_ratio,abs(energy_consumption2));
% %ylim([0 0.8]);
% title 'FSG Endurance Power Limit PT18';
% xlabel 'Power Limit [kW]'
% ylabel 'Energy usage per lap [kWh]'
% 
% plot(power_ratio,abs(energy_consumption3));
% ylim([0 0.6]);
% title 'FSG Endurance Power Limit PT18';
% xlabel 'Power Limit [kW]'
% ylabel 'Energy usage per lap [kWh]'
% 
% plot(I2,laptimes);
% title 'FSG Energy Managment Strategies PT18';
% xlabel 'Average Current I² [A²]'
% ylabel 'Laptime [sec.]'
% 
% hold on 
% 
% plot(I2_3,laptimes3);
% legend('Velocity limited', 'Power limited');
% xlim([0 55]);
% ylim([75 140]);
% 
% %% EMS Strategies
% % FSA 
% plot(abs(energy_consumption1),laptimes1,'DisplayName','Velocity limited');
% title 'FSA Energy Managment Strategies PT18';
% xlabel 'Energy Consumption [kWh]'
% ylabel 'Laptime [sec.]'
% 
% hold on 
% 
% plot(abs(energy_consumption3),laptimes3,'DisplayName','Power limited');
% legend();
% xlim([0 0.45]);
% ylim([75 140]);
% 
% plot(average_power1,laptimes1,'DisplayName','Velocity limited');
% title 'FSA Energy Managment Strategies PT18';
% xlabel 'Average Power [kW]'
% ylabel 'Laptime [sec.]'
% 
% hold on 
% 
% plot(average_power3,laptimes3,'DisplayName','Power limited');
% legend();
% ylim([75 140]);
% 
% % FSG
% 
% plot(abs(energy_consumption),laptimes,'DisplayName','Velocity limited');
% title 'FSG Energy Managment Strategies PT18';
% xlabel 'Energy Consumption [kWh]'
% ylabel 'Laptime [sec.]'
% 
% hold on 
% 
% plot(abs(energy_consumption2),laptimes2,'DisplayName','Power limited');
% legend();
% xlim([0 0.45]);
% ylim([75 140]);
% 
% plot(average_power1,laptimes1,'DisplayName','Velocity limited');
% title 'FSG Energy Managment Strategies PT18';
% xlabel 'Average Power [kW]'
% ylabel 'Laptime [sec.]'
% 
% hold on 
% 
% plot(average_power3,laptimes3,'DisplayName','Power limited');
% legend();
% ylim([75 140]);
