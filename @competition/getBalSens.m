function [obj] = getBalSens(obj,base_param_set)

%% base parameter
base_param_set.Aero.Map = 0;



%% simulate base parameter
param = base_param_set;
competitor(1) = contestant('Base Parameter',param);
competitor(1).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(1));

%mass
param = base_param_set;
param.Mass = base_param_set.Mass - 10;
competitor(2) = contestant('Mass -10kg',param);
competitor(2).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(2));

%Efficiency
param = base_param_set;
param.PowerTrain.efficiency= base_param_set.PowerTrain.efficiency*1.1;
competitor(3) = contestant('Efficiency',param);
competitor(3).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(3));

%CoG
param = base_param_set;
param.Cog.z = base_param_set.Cog.z - 0.01;
competitor(4) = contestant('CoG Height -1cm',param);
competitor(4).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(4));

%cL
param = base_param_set;
param.Aero.cL = base_param_set.Aero.cL + 0.5;
param.Aero.cL_drson = base_param_set.Aero.cL_drson + 0.5;
competitor(5) = contestant('Lift +100N',param);
competitor(5).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(5));
%cW
param = base_param_set;
param.Aero.cD = base_param_set.Aero.cD - 0.5;
param.Aero.cD_drson = base_param_set.Aero.cD_drson - 0.5;
competitor(6) = contestant('Drag -100N',param);
competitor(6).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(6));

% grip
param = base_param_set;
param.mu_track = base_param_set.mu_track*1.05;
competitor(7) = contestant('Grip +5%',param);
competitor(7).fuel_type = 'e85';
obj = obj.addCompetitor(competitor(7));




%% calculate objetition
obj = obj.calculateEndurance();
obj = obj.calculateAutoX();
obj = obj.calculateSkidPad();
obj = obj.calculateEfficiencyE();
obj = obj.calculateAccel();


obj.showPoints_stacked();
points = obj.points;

saveFig(['competition_balsens_',obj.name]);
end