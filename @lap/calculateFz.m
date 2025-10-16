function Fz = calculateFz(obj,parameters)
%CALCULATEFZ Summary of this function goes here
%   Detailed explanation goes here

ax = obj.ax;
ay = obj.ay;
ay(isinf(ay)) = 28;
ay(isnan(ay)) = 0;
ax(isinf(ax)) = 15;
ax(isnan(ax)) = 0;

vel = obj.vel;
drs = obj.drs_ind;
weight_dist = parameters.WeightDistr;
mass = parameters.Mass;
cog_z = parameters.Cog.z;
l = parameters.Wheelbase;
track_f = parameters.TrackF;
track_r = parameters.TrackR;
g = 9.81;
air_den = 1.2041;
Aero_dist = drs;
Aero_cL= drs;
Aero_A = drs;  
time_seg = obj.track.u./obj.vel;

for i = 1:length(drs)
    if ay(i) == Inf
        ay(i) = NaN;
    end
    
    if drs(i) == 0
        Aero_cL(i) = parameters.Aero.cL;
        Aero_A(i) = parameters.Aero.FArea; 
        Aero_dist(i) = parameters.Aero.Distr;
    else 
        Aero_cL(i)= parameters.Aero.cL_drson;
        Aero_A(i)= parameters.Aero.FArea_drson;
        Aero_dist(i) = parameters.Aero.Distr_drson;
    end   
end

if isfield(parameters, 'Aero') && isfield(parameters.Aero, 'PG')
    PG = parameters.Aero.PG;
else
    PG = 0;
end

Fd_f = air_den.*Aero_cL.*Aero_A.*0.5.*Aero_dist.*vel.^2+PG/2;
Fd_r = air_den.*Aero_cL.*Aero_A.*0.5.*(1-Aero_dist).*vel.^2+PG/2;

Fz_FL = 0.5*(mass*g*weight_dist+Fd_f-mass*ax*(cog_z/l))+mass*ay*weight_dist*(cog_z/track_f);
Fz_FR = 0.5*(mass*g*weight_dist+Fd_f-mass*ax*(cog_z/l))-mass*ay*weight_dist*(cog_z/track_f);
Fz_RL = 0.5*(mass*g*(1-weight_dist)+Fd_r+mass*ax*(cog_z/l))+mass*ay*(1-weight_dist)*(cog_z/track_r);
Fz_RR = 0.5*(mass*g*(1-weight_dist)+Fd_r+mass*ax*(cog_z/l))-mass*ay*(1-weight_dist)*(cog_z/track_r);

Fz.Fz_FL = Fz_FL;
Fz.Fz_FR = Fz_FR;
Fz.Fz_RL = Fz_RL;
Fz.Fz_RR = Fz_RR;

end

