% dynamic Fz calculation v1
% includes roll and weight transfer, ride height change, no aero map

function [dyn_rh,data,Fz] = dynamicFz_aeromap(obj,a_x,a_y,vx,dyn_rh,steering_angle)
%% Einspurmodelle 10      S2016/DAQ/Literatur/10_Einspurmodelle
lf = obj.Wheelbase * (1-obj.WeightDistr);
lr = obj.Wheelbase * obj.WeightDistr;

h_w = obj.RC_SM_z;
h_s = obj.Cog.z;

% Rollen berücksichtigt, Nicken nicht
% benötigte variablen
S_fv =  obj.TrackF/2;     % Normalabstand Feder Vorne
S_fh =  obj.TrackR/2;     % Normalabstand Feder Hinten
S_stv = obj.TrackF/2;     % Normalabstand Stabi Vorne
S_sth = obj.TrackR/2;     % Normalabstand Stabi Hinten
C_fv =  obj.k_spring_f./obj.MR_spring_f.^2;      % Federsteifigkeit Vorne
C_fv3 = obj.k_spring_f3./obj.MR_spring_f3.^2;    % dritte Federsteifigkeit Vorne
C_fh =  obj.k_spring_r./obj.MR_spring_r.^2;      % Federsteifigkeit Hinten
C_stv = obj.k_arb_f./obj.MR_arb_f.^2;     % Torsionssteifigkeit Vorne
C_sth = obj.k_arb_r./obj.MR_arb_r.^2;     % Torsionssteifigkeit Hinten

% Glg 10.104        nenner, zähler  um phi zu berechnen
nn = obj.Mass*a_y*(h_s-h_w);
zl = 2*(S_fv.^2*C_fv+(C_stv*S_stv)/2+S_fh.^2*C_fh+(C_sth*S_sth)/2);
phi = nn./zl;       % Phi Berechnung

% Glg 10.98 bis 7.101
F_flv = -C_fv*S_fv*phi;
F_frv = C_fv*S_fv*phi;
F_flh = -C_fh*S_fh*phi;
F_frh = C_fh*S_fh*phi;

% Glg 10.102 und 10.103
F_stlv = -0.5*C_stv*phi;
F_strv = 0.5*C_stv*phi;
F_stlh = -0.5*C_sth*phi;
F_strh = 0.5*C_sth*phi;

% Glg 10.105 - 10.108
A_lv = F_flv + F_stlv;
A_rv = F_frv + F_strv;
A_lh = F_flh + F_stlh;
A_rh = F_frh + F_strh;

A = [A_lv, A_rv, A_lh, A_rh];

% Glg 10.109 und 10.110

Mav = S_fv*(F_flv - F_frv) + S_stv*(F_stlv - F_strv);
Mah = S_fh*(F_flh - F_frh) + S_sth*(F_stlh - F_strh);

Fzmav = [-Mav/obj.TrackF,...
    Mav/obj.TrackF,...
    -Mah/obj.TrackR,...
    Mah/obj.TrackR];

%% Aerodynamics
% cL Calculation depending on Ride Height

rh_front = (dyn_rh(:,1)+dyn_rh(:,2))/2;
rh_rear = (dyn_rh(:,3)+dyn_rh(:,4))/2;

% todo DRS application

if ~isempty(obj.Aero.Map)
    if ~isfield(obj.Aero.Map, 'type')
        error(['aero map type not found - aero map must contain string',...
            ' "type" that defines the aero map type']);
    end
    switch obj.Aero.Map.type
        case 'ride_height_map'
            % interpolate cLA from rh map
            cLA = interp2(obj.Aero.Map.rear,obj.Aero.Map.front,...
                obj.Aero.Map.cLA_map,rh_rear,rh_front,'spline');
            
            % interpolate cDA from rh map
            cDA = interp2(obj.Aero.Map.rear,obj.Aero.Map.front,...
                obj.Aero.Map.cDA_map,rh_rear,rh_front,'spline');
            
            % interpolate AeroDistr from rh map
            AeroDistr = interp2(obj.Aero.Map.rear,obj.Aero.Map.front,...
                obj.Aero.Map.AeroDistr_map,rh_rear,rh_front,'spline');
        case 'steering_angle_map'
            % interpolate cLA from steering map
            cLA = interp1(obj.Aero.Map.delta, obj.Aero.Map.cLA_map,...
                steering_angle);
            
            % interpolate cLA from steering map
            cDA = interp1(obj.Aero.Map.delta, obj.Aero.Map.cDA_map,...
                steering_angle);
            
            % interpolate cLA from steering map
            AeroDistr = interp1(obj.Aero.Map.delta,...
                obj.Aero.Map.AeroDistr_map, steering_angle);
    end
else
    cLA = obj.Aero.cL*obj.Aero.FArea*ones(numel(vx),1);
    cDA = obj.Aero.cD*obj.Aero.FArea*ones(numel(vx),1);
    AeroDistr = obj.Aero.Distr*ones(numel(vx),1);
end
% resulting Fz Aero
AirDen = 1.2041; % in kg/m^3
FAero = (0.5 .* cLA .* AirDen .* vx.^2).* ...
    [AeroDistr/2,AeroDistr/2,(1-AeroDistr)/2,(1-AeroDistr)/2];


%% combining Aero and 10_Einspurmodelle
% lr/(Wheelbase*2) wegen 1/4 masse auf rad und 2*hs/Wb wegen Hebel
Fz_geom = [obj.Mass*(lr*9.81/(obj.Wheelbase*2)-h_w*lr*a_y/(obj.TrackF*obj.Wheelbase)),...
    obj.Mass*(lr*9.81/(obj.Wheelbase*2)+h_w*lr*a_y/(obj.TrackF*obj.Wheelbase)),...
    obj.Mass*(lf*9.81/(obj.Wheelbase*2)-h_w*lf*a_y/(obj.TrackR*obj.Wheelbase)),...
    obj.Mass*(lf*9.81/(obj.Wheelbase*2)+h_w*lf*a_y/(obj.TrackR*obj.Wheelbase))];

% longitudinal weight transfer (w/o anti geometry, pitch center etc.)
Fz_ax = obj.Mass*0.5*[-h_s*a_x/(obj.Wheelbase),...
    -h_s*a_x/(obj.Wheelbase),...
    +h_s*a_x/(obj.Wheelbase),...
    +h_s*a_x/(obj.Wheelbase)];

Fz = Fz_geom + Fz_ax + A + FAero; % eventuell + MAV (kontrollieren)

% Aero Values (for Fx and Data output)

data.cLA = cLA;
data.cDA = cDA;
data.AeroDistr = AeroDistr;

data.phi = phi;

% dynamic Ride Height
rh_change_roll =  [S_fv*phi,...
    -S_fv*phi,...
    S_fh*phi,...
    -S_fh*phi];

F_front = FAero(:,1)+FAero(:,2) + Fz_ax(:,1) + Fz_ax(:,2);
F_rear  = FAero(:,3)+FAero(:,4) + Fz_ax(:,3) + Fz_ax(:,4);

rh_change_aero_f = F_front./(2*C_fv+C_fv3);
rh_change_aero_r = F_rear./(2*C_fh);
rh_change_aero = [rh_change_aero_f,...
    rh_change_aero_f,...
    rh_change_aero_r,...
    rh_change_aero_r];
dyn_rh = obj.static_rh.*ones(numel(rh_change_aero_f),1) + rh_change_roll -rh_change_aero;

names = {'Fz Geom','Fz Ma', 'F A', 'F Aero'};
FL = [Fz_geom(:,1)+Fz_ax(:,1); Fzmav(:,1); A(:,1); FAero(:,1)];
FR = [Fz_geom(:,2)+Fz_ax(:,2); Fzmav(:,2); A(:,2); FAero(:,2)];
RL = [Fz_geom(:,3)+Fz_ax(:,3); Fzmav(:,3); A(:,3); FAero(:,3)];
RR = [Fz_geom(:,4)+Fz_ax(:,4); Fzmav(:,4); A(:,4); FAero(:,4)];
% T = table(names',FL, FR, RL, RR);
% disp(T);
end