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

% Korrekturfaktoren
correction_factor_cL = 0.87;
correction_factor_cd = 0.93;

% Gegebene (korrigierte) Referenzwerte für P3 und P5
P3.Aero.cL = 4.78635 * correction_factor_cL;
P3.Aero.cD = 1.50567 * correction_factor_cd;
P5.Aero.cL = 4.70298 * correction_factor_cL;
P5.Aero.cD = 1.45470 * correction_factor_cd;

% Lineare Inter-/Extrapolation von cL und cD für P1..P7 anhand der Punkte (3, P3) und (5, P5)
idx_all = 1:7;
cL_all = interp1([3 5], [P3.Aero.cL, P5.Aero.cL], idx_all, 'linear', 'extrap');
cD_all = interp1([3 5], [P3.Aero.cD, P5.Aero.cD], idx_all, 'linear', 'extrap');

P1.PowerTrain.max_velocity=20;
P2.PowerTrain.max_velocity=20;
P3.PowerTrain.max_velocity=20;
P4.PowerTrain.max_velocity=20;
P5.PowerTrain.max_velocity=20;
P6.PowerTrain.max_velocity=20;
P7.PowerTrain.max_velocity=20;

% Zuweisung zu den einzelnen Parametern
P1.Aero.cL = cL_all(1);  P1.Aero.cD = cD_all(1);
P2.Aero.cL = cL_all(2);  P2.Aero.cD = cD_all(2);
P3.Aero.cL = cL_all(3);  P3.Aero.cD = cD_all(3);  % bleibt konsistent mit Vorgabe
P4.Aero.cL = cL_all(4);  P4.Aero.cD = cD_all(4);
P5.Aero.cL = cL_all(5);  P5.Aero.cD = cD_all(5);  % bleibt konsistent mit Vorgabe
P6.Aero.cL = cL_all(6);  P6.Aero.cD = cD_all(6);
P7.Aero.cL = cL_all(7);  P7.Aero.cD = cD_all(7);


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
P_all = {P1, P2, P3, P4, P5, P6, P7};

% Namen vergeben: für P3/P5 die bisherigen Bezeichnungen beibehalten
names = {'P1', 'P2', '4 flap', 'P4', '3 flap', 'P6', 'P7'};

% Für jedes Pk einen contestant anlegen und Fuel-Type setzen
ev_all = cell(1,7);
for k = 1:7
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

%% Plot: cL über cD für alle 7 Punkte (P1..P7)

% Werte einsammeln
cL = [P1.Aero.cL, P2.Aero.cL, P3.Aero.cL, P4.Aero.cL, P5.Aero.cL, P6.Aero.cL, P7.Aero.cL]/correction_factor_cL;
cD = [P1.Aero.cD, P2.Aero.cD, P3.Aero.cD, P4.Aero.cD, P5.Aero.cD, P6.Aero.cD, P7.Aero.cD]/correction_factor_cd;

% Plot mit Verbindungslinie (Indexreihenfolge 1..7)
figure('Name','c_L über c_D');
hLine = plot(cD, cL, '-o', 'LineWidth', 1.5, 'MarkerSize', 7); 
grid on; box on; hold on;
xlabel('c_D');
ylabel('c_L');
title('c_L über c_D für P1..P7');

% Punkte beschriften
labels = arrayfun(@(k) sprintf('P%d',k), 1:7, 'UniformOutput', false);
dx = 0.01*(max(cD)-min(cD)); if dx==0, dx = 1e-3; end
dy = 0.01*(max(cL)-min(cL)); if dy==0, dy = 1e-3; end
text(cD + dx, cL + dy, labels, 'FontSize', 9);

% (Optional) P3 und P5 hervorheben
hP3 = scatter(cD(3), cL(3), 70, 'filled');
hP5 = scatter(cD(5), cL(5), 70, 'filled');

legend([hLine, hP3, hP5], {'Inter-/Extrapolation', 'P3 (4 flap)', 'P5 (3 flap)'}, 'Location','best');
axis tight;
