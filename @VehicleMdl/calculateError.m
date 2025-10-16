% function returns the error of given vs, beta, delta, SR and accelerations
% the function output is minimized using a solver in the class VehicleMdl
% experimental solver in solver idea pazza

function [err,d] = calculateError(obj,vx, beta, delta, SR,vars)

%d returns all the data

a_y = vars(:,1);
a_x = vars(:,2);

% starting value for dyn_rh
dyn_rh = obj.static_rh.*ones(numel(vx),1);
temp_i = 0;
while true
    temp_i = temp_i +1;
    [dyn_rh_new,data,Fz]= obj.dynamicFz_aeromap(a_x,a_y,vx,dyn_rh);
    if(temp_i>4)
        break
    end
    err_rh = sum(dyn_rh_new.^2-dyn_rh.^2,2);
    %     disp(err_rh);
    dyn_rh = dyn_rh_new;
    dyn_rh(dyn_rh<0) = 0;
end
if(median(err_rh)>0.0001)
    warning('average error of dynamic higher than 0.1 mm')
end
% [Fz,dyn_rh_new,data] = eval([obj.options.Fz_calc,'(obj,a_x,a_y,vx,dyn_rh)']);



% cLA = AeroData.cLA;
% cDA = AeroData.cDA;
% AeroDistr = AeroData.AeroDistr;

% Calculate Slip Angle (SA)

psi_dot = a_y ./ vx ;    % No convergence when psi_dot ~= 0!
SA = gSA(obj,vx,beta,psi_dot,delta); % C. Patton p.42

IA = ones(numel(vx),1)*obj.static_camber;

% Save previous Fz
%                     Fz_k = Fz;

Fz(Fz<0) = 1;
% Tire Model
SA = SA .* [-1,1,-1,1];
SA = rad2deg(SA);
IA = IA*0;
[FxT,FyT,Mz] = obj.tire.gForces(Fz,SA,SR,IA,obj.mu_track,obj.tire_temp*ones(numel(vx),1));

% Mirror LHS Tire forces
FyT = FyT.*[-1,1,-1,1];
SA = SA.*[-1,1,-1,1];
Mz  = Mz .*[-1,1,-1,1];

% Limit Fx to Max Engine Torque and get engine speed
if(obj.PowerTrain.diff_setting ==1)
    [FxT_mot, nmot] = obj.limitFx(vx, SR, FxT, obj.tire.r_0);
else
    [FxT_mot, nmot] = obj.limitFx_nodiff(vx, SR, FxT, obj.tire.r_0);
end
[FxF_brake,FxR_brake] = obj.limitFx_braking(FxT);
 
FxT(FxT(:,1)<0,:) = [FxF_brake,FxF_brake, FxR_brake,FxR_brake];
FxT(FxT(:,3)>=0,:) = FxT_mot(FxT(:,3)>=0,:);

ind = FxT>0;
FxT(ind(:,1),1)=0;
FxT(ind(:,2),2)=0;

% Transform in Vehicle Coordinate System
Fx = cos(delta) .* FxT - sin(delta) .* FyT;
Fy = sin(delta) .* FxT + cos(delta) .* FyT;

% Long/Lat Accelerations
FxAero = 0.5 * data.cDA * 1.2041 .* vx.^2;

% Rolling Force

FxRoll = 0.015*sum(Fz,2);

a_x_k = a_x;
a_y_k = a_y;

a_x = (sum(Fx,2)-FxAero-FxRoll)/ obj.Mass;
a_y = sum(Fy,2) / obj.Mass ; % replace w/ Newton Solver.

% Yaw Accelerations
lx = [-obj.TrackF/2,obj.TrackF/2,-obj.TrackR/2,obj.TrackR/2];
ly = [(1-obj.WeightDistr)*obj.Wheelbase.*[1,1],-obj.WeightDistr*obj.Wheelbase.*[1,1]];
psi_dotdot = sum(Fx.*lx + Fy.*ly + Mz,2) / obj.InertiaZ;

% Calculate error

err_ay = abs(a_y_k-a_y);
err_ax = abs(a_x_k-a_x);
% err_dyn_rh = abs(dyn_rh-dyn_rh_new);
err = [err_ay, err_ax];
d.psi_dotdot = psi_dotdot;
d.ay = a_y;
d.ax = a_x;
d.vx = vx;
d.dyn_rh = dyn_rh;
d.Fz_data = data;
end