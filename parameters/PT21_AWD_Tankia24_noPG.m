
parameters_name = 'RWD Fischer';

%% mass                      
Mass_car = 170;                 % car mass in kg
Mass_driver = 80;               % driver mass in kg
Mass = Mass_car + Mass_driver;  % total mass in kg
Mass_USf = 7.5;                 % unsuspended mass front in kg
Mass_USr = 7.2;                 % unsuspended mass rear in kg
WeightDistr = 0.5;              % weight distribution in - front
WeightDistr_SM = (Mass * WeightDistr - 2*Mass_USf)/(Mass - 2*(Mass_USf + Mass_USr));
Mass_S = Mass-2*Mass_USf-2*Mass_USr; % suspended mass in kg
Mass_Sf = Mass_S*WeightDistr_SM;     % suspended mass front in kg
Mass_Sr = Mass_S*(1-WeightDistr_SM); % suspended mass rear in kg
InertiaX = 52.5;                % Inertia in kgm^2 around x axis
InertiaY = 131.22;              % Inertia in kgm^2 around y axis
InertiaZ = 100;                 % Inertia in kgm^2 around z axis


%% geometry
Wheelbase = 1.55;               % in m
TrackF = 1.180;                 % in m
TrackR = 1.180;                 % m      
Cog.z = 0.288;                  % center of gravity of the whole car in m
Cog.SM_z = 0.2952;              % center of gravity of suspended mass in m
Cog.SMf_z = 0.3186;             % cog front axle in m         
Cog.SMr_z = 0.2755;             % cog rear axle in m
Cog.y = 0;                      % in m
Cog.x = (1-WeightDistr)*Wheelbase; % in m

RC_SM_z = 0.0422;               % roll center at x-center of gravity of susp. mass in m
RC_SMf_z = 0.04;                %... front axle
RC_SMr_z = 0.044;               %... rear axle
PC_SM_z = 0.06228;              %pitch center at x-center of gravity of susp. mass in m

l_SMf = (1-WeightDistr_SM)*Wheelbase; %lever between cogSM and front axle
l_SMr = WeightDistr_SM*Wheelbase;     %... rear axle



%% springs and dampers
static_rh = [0.03, 0.03, 0.03, 0.03];       % static ride height in m 
k_spring_f = 65600;                         % in N/m
d_damper_f = 5600;                          % in Ns/m
MR_spring_f = 1.05;                         % in -
k_spring_f_tire = k_spring_f/MR_spring_f^2;
d_damper_f_tire = d_damper_f/MR_spring_f^2;

k_spring_f3 = 120000;                       % in N/m
b_jdamper = 60;                             % in kg
MR_spring_f3 = 1.025;                       % in -
k_spring_f3_tire = k_spring_f3/MR_spring_f3^2; 
b_jdamper_tire = b_jdamper/MR_spring_f3^2;

k_spring_r = 61300;                         % in N/m
d_damper_r = 5000;                          % in Ns/m
MR_spring_r = 1.03;                         % in -
k_spring_r_tire = k_spring_r/MR_spring_r^2;
d_damper_r_tire = d_damper_r/MR_spring_r^2;

k_arb_f = 12.6432;                          % in Nm/°
MR_arb_f = 0.189;                           % in -
k_arb_f_tire = k_arb_f/MR_arb_f^2;

k_arb_r = 1.825;                            % in Nm/°
MR_arb_r = 0.116;                           % in -
k_arb_r_tire = k_arb_r/MR_arb_r^2;

run('nonlinear_damping.m')                  % get nonlinear lookup table

%% tire
tire_name = 'LC016_width_pressure_temp.mat';  % file name of TM Simple param set
tire_radius = 0.2032;                        % m
tire_temp = 55;                             % °C
mu_track = [1.5, 1.5];                      % coefficient of friction [longitudinal, lateral] in -
k_tire_f = 95130;                           % in N/m
k_tire_r = 95130;                           % in N/m
static_toe = [0.5, 0.5, -0.5 ,-0.5];                  % static toe in °
static_camber = [-0.3,-0.3,0,0];            % static camber °
rws = 0;                                    % rear wheel steering 0... off, 1... on
inertia_tire = 0.071; %kgm²
inertia_rim = 0.0094; %kgm²

%% ackermann look up table
ackermann.mode = 2;                         % 1 ... calculates from pickup points, value... calculates from value [-1...1] from -100% to 100%
                                            % 2 ... calculates from lookup table                                
ackermann.delta_in = linspace(-80,80,100);
[FR, FL] = getAckermann(ackermann.delta_in');% lookup table for ackermann
ackermann.FL = FL;
ackermann.FR = FR;
ackermann.steering_ratio = 4.05;            % 3 ... if ackermann 0, steering ratio

%% Aerodynamics
Aero.drson = 1;             % 0...drsoff, 1...drson
Aero.cL = 4.81;             % coefficient of Lift
Aero.cL_drson = 3.5;       % ... when drs = on
Aero.cD = 1.45;             % coefficient of Drag 
Aero.cD_drson = 0.99;       % ... when drs = on
Aero.FArea = 1.28;          % frontal area
Aero.FArea_drson = 1.05;    % ... when drs = on
Aero.Distr = 0.53;          % aerodynamic balance in - front
Aero.Distr_drson = 0.6;     % ... when drs = on

%Letzte Aero-Validierung Kofler Bac Arbeit Downforce 13% weniger und Drag 7% weniger als Simulation 
Aero.cL = Aero.cL*0.87;   
Aero.cL_drson = Aero.cL_drson*0.87;
Aero.cD = Aero.cD*0.93;
Aero.cD_drson = Aero.cD_drson*0.93;

Aero.Map = load('AeroMapPT15'); % filename of aero map, set [] if not available
Aero.Map = [];

Aero.cL_scaling = 4.1;      % cL at which AeroMap was generated
Aero.cD_scaling = 1.35;     % cD ...

%% battery
Battery.S = 143; %cells in series
Battery.P = 2; %cells parallel
Battery.cell_type = 'SLPBA942126';
Battery.DCIR = 1.3*10^-3; %ohmic inner resitance in Ohm 0.0114
% Battery.mAh = 7300;
Battery.numbers_of_cells = Battery.S*Battery.P;
% Battery.kapa = Battery.mAh/1000*3.6*Battery.numbers_of_cells/1000;% kWh; 3.7 für PouchZellen;3.6 für Rundzellen
Battery.kapa = 6.5;% kWh
%Battery.energydensity = 0.186; % kWh/kg Energiedichte des Zellenpakets

EMS = false; %Optimizing Energy consumption

%% Engine
% Torque Curves "Leistungskennfeld" for different throttle positions
% 20 to 90 need to be added

% load('AMK_Kennfeld_version1');
Engine = load('fischer.mat');
Engine.Power = Engine.Power_scaling;  % this parameter can be changed to increase power in kW
Engine.current_coefficient = 62.2/30; % Coeff. for calculation engine current [A/Nm]
Engine.iron_losses = load('Stator_iron_losses.mat');
Engine.rotor_losses = load('rotor_losses.mat'); 
Engine.depth_of_simulation = 0; % Different depths of engine calulation 0 = Simple (Torque,Power,rpm Data) 1 = Simulation with losses


PowerTrain.akku_recuperating = 1; % 0 = No recuperation 1 = Recuperation on
PowerTrain.akku_efficiency_laden = 0.95;
PowerTrain.efficiency = 0.91; %Wirkungsgrad Motor + Inverter + Getriebe gemessen Prüfstand 2020 siehe Bachelorarbeit Florian Roiser 2025
PowerTrain.akku_efficiency_entladen = 1; %im PowerTrain.efficiency berücksihtigt
PowerTrain.inverter_efficiency = 1; %im PowerTrain.efficiency berücksihtigt
PowerTrain.DrivenWheels = [1, 1, 1, 1]; % Werte 1 und 2 Vorderachse 3 und 4 Hinterachse

PowerTrain.max_velocity = 135/3.6; % kann mit main_lapsim_optimize_speed.m herausgefahren werden für den gewünschten Energieverbrauch

PowerTrain.GearRatio = 12.314;
PowerTrain.recu_ratio = 0.5; %Anteil der Bremsenergie der Rekuperiert wird
PowerTrain.inertia_rotor = 0.00033; % Aus Fischer Datenblatt
PowerTrain.inertia_red = inertia_tire+inertia_rim+PowerTrain.inertia_rotor*PowerTrain.GearRatio^2;
PowerTrain.lambda_drivetrain = 1 + (4 - sum(PowerTrain.DrivenWheels))*(inertia_rim + inertia_tire)/(tire_radius^2*Mass)+(sum(PowerTrain.DrivenWheels))*((inertia_rim + inertia_tire)/(tire_radius^2*Mass)+(PowerTrain.inertia_red)/(tire_radius^2*Mass));

PowerTrain.brake_balance = 0.55;

torque_vectoring = 'off';
PowerTrain.akku_limit = 80000;
