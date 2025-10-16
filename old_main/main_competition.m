clc; 
close all;
clear all;
%%

%% initialize
run('matlab_settings');
comp = competition('hockenheim_endurance',18,'hockenheim_endurance','fsg'); %first track is the endurance track


%% generate parameters

P4n = parameterfile2struct('PT21_AWD_Tankia24_noPG');
P4n.PowerTrain.max_velocity=21.1814;
P4n.Mass=140+80;
P4 = parameterfile2struct('PT21_AWD_Tankia24_noPG');
P4.PowerTrain.max_velocity=21.1814;
P4.Aero.cL = P4.Aero.cL_drson;
P4.Aero.cD = P4.Aero.cD_drson;
P4.Aero.drson = 0;
P4.Mass=140+80;
% P3n = parameterfile2struct('ev_4WD_PT21_froiser_final');
% P3n.PowerTrain.max_velocity=18.4985;
% P3n.Mass=130+80;
% P3 = parameterfile2struct('ev_4WD_PT21_froiser_final');
% P3.PowerTrain.max_velocity=17;
% P3n = parameterfile2struct('ev_4WD_PT19_SLPBA444124');
% P3 = parameterfile2struct('ev_4WD_PT19_SLPBA744120');
% FWD = parameterfile2struct('ev_4WD_PT19');
% RWD = parameterfile2struct('ev_4WD_PT20');
% small_akku = parameterfile2struct('ev_RWD_PT17');
% in_chassis = parameterfile2struct('ev_RWD_PT18_FSO');

%% initialize competition
ev_4WD_thien = contestant('DRS on demand',P4n);
ev_RWD_thien = contestant('DRS always on',P4);
% smaller_akku = contestant('130kg 4.4kWh',P3n');
% ev_in_chassis = contestant('61km/h',P3);

% not needed for electric car, but sim needs it 
ev_4WD_thien.fuel_type = 'e85';
ev_RWD_thien.fuel_type = 'e85';
% smaller_akku.fuel_type = 'e85';
% ev_in_chassis.fuel_type = 'e85';

% add competitors to competition
comp = comp.addCompetitor(ev_4WD_thien);
comp = comp.addCompetitor(ev_RWD_thien);
% comp = comp.addCompetitor(smaller_akku);
% comp = comp.addCompetitor(ev_in_chassis);



%% calculate competition
comp = comp.calculateEndurance();
comp = comp.calculateAutoX();
comp = comp.calculateSkidPad();
comp = comp.calculateEfficiencyE();
comp = comp.calculateAccel();

%% show results
figure();
comp = comp.showPoints();
saveFig('concept_comparison_competition_FSG');

figure();
comp.showEnergyConsumed();
saveFig('concept_comparison_competition_energy_consumption_FSG');