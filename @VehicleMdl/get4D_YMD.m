%% creates 4 dimensional YMD
% 25.06.2018 added a_x error

%%
function out = get4D_YMD(obj,input)
% input
vx = input(:,1);             % vx
beta = deg2rad(input(:,2));  % chassis slip angle
delta_in = (input(:,3));     % steering angle
SR_tmp = input(:,4);         % slip ratio

% calculate steering angles on wheels
delta = obj.steering2wheel(delta_in,vx);
delta = deg2rad(delta);

% Front SR <= 0 (-> Braking/Free Rolling only, no acceleration)
% SR_tmpF = SR_tmp;
% SR_tmpF(SR_tmp>0) = 0;
SR = [SR_tmp,SR_tmp,SR_tmp,SR_tmp];
% TODO: MAX SR Tire/Engine,Diff
%       replace SR with Throttle/Brake Input

out.vx = [];
out.beta = [];
out.delta = [];
out.delta_in = [];
out.SR = [];
out.SA = [];
out.Fz = [];
out.Fy = [];
out.Fx = [];
out.psi_dotdot = [];
out.ax = [];
out.ay = [];
out.phi = [];
out.Fzmav = [];
out.Fzm = [];
out.Fzr = [];
out.nmot = [];
out.err_ax = [];
out.dyn_rh = [];
out.cLA = [];
out.cDA = [];
out.AeroDistr = [];
% pre allocation
a_y = zeros(numel(delta,1),1);
nmot = zeros(numel(delta,1),1);
a_x = a_y;
a_y_k = a_y;
a_x_k = a_x;
% starting Ride Height
dyn_rh = obj.static_rh.*ones(length(delta),4);

ii=0; err_ay = 1; % ensure that err_ay is not empty

epsilon_ay = 1e-1;
epsilon_ax = 1e-1;
write_log(sprintf('calculating %d point YMD', length(input)), 1)
progress_time = 10;
last_time = datetime('now');
start_time = last_time;
while ~isempty(err_ay)
    %     disp(length(isnan(a_x)));
    if ii > obj.options.max_iterations
        write_log('max iterations reached', 2);
        break
    end
    ii=ii+1;
    %                 disp(ii);
    
    % could be only executed after a certain amount of loops
    % (e.g. if ii> 500 switch to bisection
    
    %                 a_y = a_y_k - (a_y-a_y_k).*(a_y_k-a_y)./(
    if ii>400
        a_y = a_y + (a_y-a_y_k)/2;
        a_x = a_x + (a_x-a_x_k)/2;
    end
    text = ['solved: ', num2str(length(out.vx)),...
        ' not solved: ', num2str(length(err_ay)),...
        ' || at iteration ', num2str(ii)];
    if seconds(datetime('now') - last_time) > progress_time
        
        write_log(text, 3);
        last_time = datetime('now');
    end
    %     disp(text);
    
    %                   only using when aero map
    
    dyn_rh = obj.static_rh.*ones(numel(vx),1);
    temp_i = 0;
    while true
        temp_i = temp_i +1;
        [dyn_rh_new,data,Fz]= obj.dynamicFz(a_x,a_y,vx,dyn_rh, delta_in);
        if(temp_i>4)
            break
        end
        err_rh = sum(dyn_rh_new.^2-dyn_rh.^2,2);
        %     disp(err_rh);
        dyn_rh = dyn_rh_new;
        dyn_rh(dyn_rh<0) = 0;
    end
    if(mean(err_rh)>0.0001)
        write_log('average error of dynamic ride height higher than 0.1 mm',1)
    end
    %
    
    cLA = data.cLA;
    cDA = data.cDA;
    AeroDistr = data.AeroDistr;
    phi = data.phi;
    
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
    
    if any(sum(isnan(FxT)))
        write_log('At least one tire NaN, dfx0 im TMsimple ist negative, weil Fz zu groß -> Reduktion von Geschwindigkeit im file lapsim.m oder Downforce',3);
    end
    
    % Mirror LHS Tire forces
    FyT = FyT.*[-1,1,-1,1];
    SA = SA.*[-1,1,-1,1];
    Mz  = Mz .*[-1,1,-1,1];
    
    % Limit Fx to Max Engine Torque and get engine speed
    %     if(obj.PowerTrain.diff_setting ==1)
    %         [FxT_mot, nmot] = obj.limitFx(vx, SR, FxT, obj.tire.r_0);
    %     else
    %         [FxT_mot, nmot] = obj.limitFx_nodiff(vx, SR, FxT, obj.tire.r_0);
    %     end
    [FxT_mot, nmot] = obj.limitFx(vx, SR, FxT, obj.tire.r_0);
    [FxF_brake,FxR_brake] = obj.limitFx_braking(FxT);
    
    FxT(FxT(:,1)<0,:) = [FxF_brake,FxF_brake, FxR_brake,FxR_brake];
    FxT(FxT(:,3)>=0,:) = FxT_mot(FxT(:,3)>=0,:);
    
    %     ind = FxT>0;
    %     FxT(ind(:,1),1)=0;
    %     FxT(ind(:,2),2)=0;
    
    % Transform in Vehicle Coordinate System
    Fx = cos(delta) .* FxT - sin(delta) .* FyT;
    Fy = sin(delta) .* FxT + cos(delta) .* FyT;
    
    % Long/Lat Accelerations
    FxAero = 0.5 * data.cDA * 1.2041 .* vx.^2;
    
    % Rolling Force
    
    FxRoll = 0.015*sum(Fz,2);
    
    a_x_k = a_x;
    %                 a_x_k = a_y_k*0;
    a_y_k = a_y;
    
    a_x = (sum(Fx,2)-FxAero-FxRoll)/(obj.Mass*obj.PowerTrain.lambda_drivetrain);
    %                 a_x = a_y*0;
    a_y = sum(Fy,2) / obj.Mass ; % replace w/ Newton Solver.
    
    % Yaw Accelerations
    lx = [-obj.TrackF/2,obj.TrackF/2,-obj.TrackR/2,obj.TrackR/2];
    ly = [(1-obj.WeightDistr)*obj.Wheelbase.*[1,1],-obj.WeightDistr*obj.Wheelbase.*[1,1]];
    psi_dotdot = sum(Fx.*lx + Fy.*ly + Mz,2) / obj.InertiaZ;
    
    % Calculate error
    
    err_ay = abs(a_y_k-a_y);
    err_ax = abs(a_x_k-a_x);
    %                 scatter(a_y,a_y_k-a_y);
    %                 hold on;
    
    replace_condition = err_ay<=epsilon_ay & err_ax<=epsilon_ax;
    
    if ii>2
        % Output parameters when less than threshold
        out.vx = [out.vx;vx(replace_condition)];
        out.beta = [out.beta;beta(replace_condition,:)];
        out.delta = [out.delta;delta(replace_condition,:)];
        out.delta_in = [out.delta_in; delta_in(replace_condition,:)];
        out.SR = [out.SR ;SR(replace_condition,:)];
        out.SA = [out.SA; SA(replace_condition,:)];
        out.Fz = [out.Fz ;Fz(replace_condition,:)];
        out.psi_dotdot = [out.psi_dotdot ;psi_dotdot(replace_condition)];
        out.ax = [out.ax ;a_x(replace_condition)];
        out.ay = [out.ay ;a_y(replace_condition)];
        out.phi = [out.phi;phi(replace_condition)];
        out.Fy = [out.Fy; Fy(replace_condition,:)];
        out.Fx = [out.Fx; Fx(replace_condition,:)];
        %         out.Fzmav = [out.Fzmav;Fzmav(replace_condition,:)];
        %         out.Fzm = [out.Fzm;Fzm(replace_condition,:)];
        %         out.Fzr = [out.Fzr;Fzr(replace_condition,:)];
        %         out.nmot = [out.nmot; nmot(replace_condition)];
        out.err_ax = [out.err_ax; err_ax(replace_condition)];
        
        if ~isempty(obj.Aero.Map)
            out.dyn_rh = [out.dyn_rh; dyn_rh(replace_condition,:)];
            out.cLA = [out.cLA; cLA(replace_condition,:)];
            out.cDA = [out.cDA; cDA(replace_condition,:)];
            out.AeroDistr = [out.AeroDistr; AeroDistr(replace_condition,:)];
        end
        % Keep variables over threshold
        vx = vx(~replace_condition);
        beta = beta(~replace_condition);
        delta = delta(~replace_condition,:);
        delta_in = delta_in(~replace_condition,:);
        SR = SR(~replace_condition,:);
        SA = SA(~replace_condition,:);
        Fz = Fz(~replace_condition,:);
        psi_dotdot = psi_dotdot(~replace_condition);
        a_y = a_y(~replace_condition,:);
        a_y_k = a_y_k(~replace_condition,:);
        a_x = a_x(~replace_condition,:);
        a_x_k = a_x_k(~replace_condition,:);
        phi = phi(~replace_condition,:);
        Fy = Fy(~replace_condition,:);
        Fx = Fx(~replace_condition,:);
        %         Fzr = Fzr(~replace_condition,:);
        %         Fzmav = Fzmav(~replace_condition,:);
        %         Fzm = Fzm(~replace_condition,:);
        %         nmot = nmot(~replace_condition);
        err_ax = err_ax(~replace_condition);
        
        if ~isempty(obj.Aero.Map)
            dyn_rh = dyn_rh(~replace_condition,:);
            cLA = cLA(~replace_condition,:);
            cDA = cDA(~replace_condition,:);
            AeroDistr = AeroDistr(~replace_condition,:);
        end
        %
        
        %                 fprintf('%f %f %f %f %f \n',err_ay(1),sum(Fy(1,:),2),a_y(1),psi_dot(1),SA(1,1))
        
        err_ay = err_ay(~replace_condition);
        %                     err3 = err3(~replace_condition);
        %                     out.ax = 0;
    end
    
end
out.error = struct('err_ay',err_ay,'err_ax', err_ax);
out.Fp = sqrt(out.Fz.^2 + out.Fy.^2);
clc_time = round(seconds(datetime('now') - start_time));
write_log(sprintf('solver finished with %s after %d seconds',text,clc_time),2);
end