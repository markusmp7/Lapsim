function [FWD,BWD,wholeGGV] = getFWD_RWD_GGV(obj,data_4D_YMD)
% todo: check psi dot dot relation
psi_dotdot = data_4D_YMD.psi_dotdot(abs(data_4D_YMD.psi_dotdot)<500);
ax_raw = data_4D_YMD.ax(abs(psi_dotdot)<500);
ay_raw = data_4D_YMD.ay(abs(psi_dotdot)<500);
vx_raw = data_4D_YMD.vx(abs(psi_dotdot)<500);

vx_unique = unique(vx_raw);

ax = [];
ay = [];
vx = [];

for vx_ind = 1:numel(vx_unique)
    vi = vx_unique(vx_ind);
    index = vx_raw==vi;
    tax = ax_raw(index);
    tay = ay_raw(index);
    
    K = convhull(tax,tay);
    
    ax_k = tax(K);
    ay_k = tay(K);
    vx_k  = vi*ones(numel(ax_k),1);
    
    %% generates a fixed point on ax-vx plane
    ax_k(end+1) = max(ax_k);
    ay_k(end+1) = 0;
    vx_k(end+1) = vi;
    
    %% generates a fixed point on ay-vx plane
    ind_accelerating = ay_k>0 & ax_k > 0;
    ind_braking = ay_k>0 & ax_k < 0;
    ay_accelerating = ay_k(ind_accelerating);
    ay_braking      = ay_k(ind_braking);
    
    [ax_a, ind_a] = min(abs(ax_k(ind_accelerating))); % represents points left and right of ay axis
    [ax_b, ind_b] = min(abs(ax_k(ind_braking))); % in order to interpolate valus for ax = 0, so ay can be found
    
    if isempty(ay_accelerating)
        ay_accelerating = 0;
        ax_a = 0;
    else
        ay_accelerating = ay_accelerating(ind_a);
    end
    
    temp_int_x = [ax_a,-ax_b];
    temp_int_y = [ay_accelerating,ay_braking(ind_b)];
    
    
    if(max(ax_k)>0)
        %% one point on positive ay
        ax_k(end+1) = 0;
        ay_k(end+1) = interp1(temp_int_x,temp_int_y,0);
        vx_k(end+1) = vi;
        %% one point on negative ay
        ax_k(end+1) = 0;
        ay_k(end+1) = -interp1(temp_int_x,temp_int_y,0);
        vx_k(end+1) = vi;
    end
    
    
    ax = [ax; ax_k];
    ay = [ay; ay_k];
    vx = [vx; vx_k];
end

for vi = 1:vx_unique(2)-vx_unique(1):min(vx_unique)
    index = vx==min(vx_unique);
    ax_k = ax(index);
    ay_k = ay(index);
    vx_k = vi*ones(numel(vx(index)),1);
    
    ax = [ax; ax_k];
    ay = [ay; ay_k];
    vx = [vx; vx_k];
end

%% whole GGV diagram

wholeGGV = GGV_diag(ax,ay,vx);
%% forward
ayFWD = ay;
axFWD = ax;
vxFWD = vx;

ind = axFWD<=0;
ayFWD(ind) = NaN;
axFWD(ind) = NaN;
vxFWD(ind) = NaN;
%lösche alle NaN
ayFWD(isnan(ayFWD)) = [];
axFWD(isnan(axFWD)) = [];
vxFWD(isnan(vxFWD)) = [];
ayFWD = abs(ayFWD);

FWD = GGV_diag(axFWD,ayFWD,vxFWD);

%% backward
ayFWD = ay;
axFWD = ax;
vxFWD = vx;

ind = axFWD>=0;
ayFWD(ind) = NaN;
axFWD(ind) = NaN;
vxFWD(ind) = NaN;
%lösche alle NaN
ayFWD(isnan(ayFWD)) = [];
axFWD(isnan(axFWD)) = [];
vxFWD(isnan(vxFWD)) = [];
ayFWD = abs(ayFWD);

BWD = GGV_diag(axFWD*-1,ayFWD,vxFWD);
end