clc; 
close all;
clear all;
%%

%% initialize
run('matlab_settings');
comp = competition('fsa',25,'fsa','fsg'); %first track is the endurance track


%% generate parameters

% Basisparameter laden
P1 = parameterfile2struct('PT22_AWD_Tankia25');
P2 = parameterfile2struct('PT22_AWD_Tankia25');
P3 = parameterfile2struct('PT22_AWD_Tankia25');
P4 = parameterfile2struct('PT22_AWD_Tankia25');
P5 = parameterfile2struct('PT22_AWD_Tankia25');
P6 = parameterfile2struct('PT22_AWD_Tankia25');
P7 = parameterfile2struct('PT22_AWD_Tankia25');
P8 = parameterfile2struct('PT22_AWD_Tankia25');
P9 = parameterfile2struct('PT22_AWD_Tankia25');
P10 = parameterfile2struct('PT22_AWD_Tankia25');
P11 = parameterfile2struct('PT22_AWD_Tankia25');
P12 = parameterfile2struct('PT22_AWD_Tankia25');
P13 = parameterfile2struct('PT22_AWD_Tankia25');
P14 = parameterfile2struct('PT22_AWD_Tankia25');
P15 = parameterfile2struct('PT22_AWD_Tankia25');
P16 = parameterfile2struct('PT22_AWD_Tankia25');
P17 = parameterfile2struct('PT22_AWD_Tankia25');
P18 = parameterfile2struct('PT22_AWD_Tankia25');
P19 = parameterfile2struct('PT22_AWD_Tankia25');
P20 = parameterfile2struct('PT22_AWD_Tankia25');

% Korrekturfaktoren
correction_factor_cL = 0.87;
correction_factor_cd = 0.93;

% Gegebene (korrigierte) Referenzwerte für P3 und P5
P1.Aero.cL = 4.78635 * correction_factor_cL;
P1.Aero.cD = 1.50567 * correction_factor_cd;
P2.Aero.cL = 4.78635 * correction_factor_cL;
P2.Aero.cD = 1.50567 * correction_factor_cd;
P3.Aero.cL = 4.78635 * correction_factor_cL;
P3.Aero.cD = 1.50567 * correction_factor_cd;
P4.Aero.cL = 4.78635 * correction_factor_cL;
P4.Aero.cD = 1.50567 * correction_factor_cd;
P5.Aero.cL = 4.78635 * correction_factor_cL;
P5.Aero.cD = 1.50567 * correction_factor_cd;
P6.Aero.cL = 4.78635 * correction_factor_cL;
P6.Aero.cD = 1.50567 * correction_factor_cd;
P7.Aero.cL = 4.78635 * correction_factor_cL;
P7.Aero.cD = 1.50567 * correction_factor_cd;
P8.Aero.cL = 4.78635 * correction_factor_cL;
P8.Aero.cD = 1.50567 * correction_factor_cd;
P9.Aero.cL = 4.78635 * correction_factor_cL;
P9.Aero.cD = 1.50567 * correction_factor_cd;
P10.Aero.cL = 4.78635 * correction_factor_cL;
P10.Aero.cD = 1.50567 * correction_factor_cd;
P11.Aero.cL = 4.70298 * correction_factor_cL;
P11.Aero.cD = 1.45470 * correction_factor_cd;
P12.Aero.cL = 4.70298 * correction_factor_cL;
P12.Aero.cD = 1.45470 * correction_factor_cd;
P13.Aero.cL = 4.70298 * correction_factor_cL;
P13.Aero.cD = 1.45470 * correction_factor_cd;
P14.Aero.cL = 4.70298 * correction_factor_cL;
P14.Aero.cD = 1.45470 * correction_factor_cd;
P15.Aero.cL = 4.70298 * correction_factor_cL;
P15.Aero.cD = 1.45470 * correction_factor_cd;
P16.Aero.cL = 4.70298 * correction_factor_cL;
P16.Aero.cD = 1.45470 * correction_factor_cd;
P17.Aero.cL = 4.70298 * correction_factor_cL;
P17.Aero.cD = 1.45470 * correction_factor_cd;
P18.Aero.cL = 4.70298 * correction_factor_cL;
P18.Aero.cD = 1.45470 * correction_factor_cd;
P19.Aero.cL = 4.70298 * correction_factor_cL;
P19.Aero.cD = 1.45470 * correction_factor_cd;
P20.Aero.cL = 4.70298 * correction_factor_cL;
P20.Aero.cD = 1.45470 * correction_factor_cd;

P1.PowerTrain.max_velocity  =20;
P2.PowerTrain.max_velocity  =21;
P3.PowerTrain.max_velocity  =22;
P4.PowerTrain.max_velocity  =23;
P5.PowerTrain.max_velocity  =24;
P6.PowerTrain.max_velocity  =25;
P7.PowerTrain.max_velocity  =26;
P8.PowerTrain.max_velocity  =27;
P9.PowerTrain.max_velocity  =28;
P10.PowerTrain.max_velocity =inf;
P11.PowerTrain.max_velocity =20;
P12.PowerTrain.max_velocity =21;
P13.PowerTrain.max_velocity =22;
P14.PowerTrain.max_velocity =23;
P15.PowerTrain.max_velocity =24;
P16.PowerTrain.max_velocity =25;
P17.PowerTrain.max_velocity =26;
P18.PowerTrain.max_velocity =27;
P19.PowerTrain.max_velocity =28;
P20.PowerTrain.max_velocity =inf;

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

%% initialize competition (auf P1..P7 erweitert)

% Alle Parameter-Objekte bündeln
P_all = {P1, P2, P3, P4, P5, P6, P7, P8, P9, P10, P11, P12, P13, P14, P15, P16, P17, P18, P19, P20};

% Namen vergeben: für P3/P5 die bisherigen Bezeichnungen beibehalten
names = {'4flaps_1_5', '4flaps_1_7', '4flaps_1_9', '4flaps_2_1', '4flaps_2_3', '4flaps_2_5', '4flaps_2_7', '4flaps_2_9', '4flaps_3_1', '4flaps_3_3'...
    '3flaps_1_5', '3flaps_1_7', '3flaps_1_9', '3flaps_2_1', '3flaps_2_3', '3flaps_2_5', '3flaps_2_7', '3flaps_2_9', '3flaps_3_1', '3flaps_3_3'};

% Für jedes Pk einen contestant anlegen und Fuel-Type setzen
ev_all = cell(1,20);
for k = 1:20
    ev_all{k} = contestant(names{k}, P_all{k});
    ev_all{k}.fuel_type = 'e85';   % nicht nötig für EV, aber Sim benötigt es
end

% (Optional) Bequeme Einzel-Handles, falls du direkt auf Pk zugreifen willst:
ev_P1 = ev_all{1};
ev_P2 = ev_all{2};
ev_P3 = ev_all{3};
ev_P4 = ev_all{4};
ev_P5 = ev_all{5};
ev_P6 = ev_all{6};
ev_P7 = ev_all{7};
ev_P8 = ev_all{8};
ev_P9 = ev_all{9};
ev_P10 = ev_all{10};
ev_P11 = ev_all{11};
ev_P12 = ev_all{12};
ev_P13 = ev_all{13};
ev_P14 = ev_all{14};
ev_P15 = ev_all{15};
ev_P16 = ev_all{16};
ev_P17 = ev_all{17};
ev_P18 = ev_all{18};
ev_P19 = ev_all{19};
ev_P20 = ev_all{20};

% ----
% Vorher vorhandene, auskommentierte Beispiele bleiben gültig:
% smaller_akku = contestant('130kg 4.4kWh', P3n');   % falls P3n existiert
% ev_in_chassis = contestant('61km/h', P3);          % Beispiel

% add competitors to competition
comp = comp.addCompetitor(ev_P1);
comp = comp.addCompetitor(ev_P2);
comp = comp.addCompetitor(ev_P3);
comp = comp.addCompetitor(ev_P4);
comp = comp.addCompetitor(ev_P5);
comp = comp.addCompetitor(ev_P6);
comp = comp.addCompetitor(ev_P7);
comp = comp.addCompetitor(ev_P8);
comp = comp.addCompetitor(ev_P9);
comp = comp.addCompetitor(ev_P10);
comp = comp.addCompetitor(ev_P11);
comp = comp.addCompetitor(ev_P12);
comp = comp.addCompetitor(ev_P13);
comp = comp.addCompetitor(ev_P14);
comp = comp.addCompetitor(ev_P15);
comp = comp.addCompetitor(ev_P16);
comp = comp.addCompetitor(ev_P17);
comp = comp.addCompetitor(ev_P18);
comp = comp.addCompetitor(ev_P19);
comp = comp.addCompetitor(ev_P20);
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

%%
% x-Werte (10 Punkte)
x = [20,21,22,23,24,25,26,27,28,Inf]';

% y-Vektor als Spalte
y = comp.points.totalp(:);

% prüfen, ob mindestens 20 Werte vorhanden sind
if numel(y) < 20
    error('comp.points.totalp hat nur %d Werte, benötigt werden mindestens 20.', numel(y));
end

% Aufteilen: erste 10 (4 flaps), zweite 10 (3flaps)
y4 = y(1:10);     % 4 flaps
y3 = y(11:20);    % 3flaps

% Plot
figure('Name','Total Dynamics Points vs Speelimit');
plot(x, y4, '-o', 'LineWidth', 1.5, 'DisplayName', '4 flaps'); hold on;
plot(x, y3, '-s', 'LineWidth', 1.5, 'DisplayName', '3 flaps');
grid on; box on;

xlabel('Speedlimit [m/s]');
ylabel('Total Dynamics Points');
title('4 flaps vs. 3flaps');
legend('Location','best');

