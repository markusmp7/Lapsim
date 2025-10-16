%% initialize
run('matlab_settings');
load('competitions\fsa_competition');
load('competitions\fsg_competition');
comp = fsg_competition;


%% generate parameters
FWD = parameterfile2struct('ev_4WD_thien');
RWD = parameterfile2struct('ev_RWD_thien');
% small_akku = parameterfile2struct('ev_4WD_thien_small_akku');
% in_chassis = parameterfile2struct('ev_4WD_thien_in_chassis');

%% initialize competition
ev_4WD_thien = contestant('4WD',FWD);
ev_RWD_thien = contestant('RWD',RWD);
% smaller_akku = contestant('Small Akku',small_akku');
% ev_in_chassis = contestant('4WD in Chassis',in_chassis);

ev_4WD_thien.fuel_type = 'e85';
ev_RWD_thien.fuel_type = 'e85';
% smaller_akku.fuel_type = 'e85';
% ev_in_chassis.fuel_type = 'e85';


comp = comp.addCompetitor(ev_4WD_thien);
comp = comp.addCompetitor(ev_RWD_thien);
% comp = comp.addCompetitor(smaller_akku);
% comp = comp.addCompetitor(ev_in_chassis);



%% calculate competition
% comp = comp.calculateEndurance();
% comp = comp.calculateAutoX();
% comp = comp.calculateSkidPad();
% comp = comp.calculateEfficiencyE();
comp = comp.calculateAccel();

%%
figure();
comp = comp.showPoints();
saveFig('concept_comparison_competition_FSG');

figure();
comp.showEnergyConsumed();
saveFig('concept_comparison_competition_energy_consumption_FSG');