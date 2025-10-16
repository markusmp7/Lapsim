function [data4D_YMD] = plotGGV_2D(obj,vx_in,color)
beta_lim    = [-5, 5];
delta_lim   = [-80, 80];
sr_lim      = [-0.3, 0.3];

beta_steps  = 21;
delta_steps = 21;
sr_steps    = 21;

beta = linspace(beta_lim(1), beta_lim(2), beta_steps);
delta = linspace(delta_lim(1), delta_lim(2), delta_steps);
SR = linspace(sr_lim(1), sr_lim(2), sr_steps);

input = combvec(vx_in,beta,delta,SR)';

data4D_YMD = obj.get4D_YMD_newton(input);
[FWD,BWD,~] = obj.getFWD_RWD_GGV(data4D_YMD);


axf = FWD.ax;
ayf = FWD.ay;
vxf = FWD.v;


axr = BWD.ax;
ayr = BWD.ay;
vxr = BWD.v;
%%
blue1 = [102,255,255]/255;
blue2 = [0,255,255]/255;
blue3 = [102,178,255]/255;
blue4 = [0,128,255]/255;
blue5 = [0,0,255]/255;

colors = [blue1; blue2; blue3; blue4; blue5];

n = 10;

ax = [];
ay = [];
vx = [];

% figure();

for i = 1:numel(vx_in)
    ind = vxf ==vx_in(i);
    axt = axf(ind);
    ayt = ayf(ind);
    points = uniquetol([axt, ayt],0.01,'ByRows',true);
    points = sortrows(points,1);
    ayi = linspace(0,max(ayt),n);
    axi = interp1(points(:,2),points(:,1),ayi);
    
    disp(i);
    ax = [ax; axi'];
    ay = [ay; ayi'];
    vx = [vx; vx_in(i) + 0*ayi'];
    h(i) = plot(axi,ayi,'color',color);
    hold on;
    plot(axi,-ayi,'color',color);
end

ax = [];
ay = [];
vx = [];
for i = 1:numel(vx_in)
    ind = vxr ==vx_in(i);
    axt = axr(ind);
    ayt = ayr(ind);
    vxt = vxr(ind);
    points = uniquetol([axt, ayt],0.01,'ByRows',true);
    points = sortrows(points,1);
    axi = linspace(0,max(axt),n);
    ayi = interp1(points(:,1),points(:,2),axi);
    
    ax = [ax; axi'];
    ay = [ay; ayi'];
    vx = [vx; vx_in(i) + 0*ayi'];
    hold on
    plot(-axi,ayi,'color',color);
    plot(-axi,-ayi,'color',color);
end

legend(h,strcat(num2str(vx_in'*3.6),' km/h'));

xlabel('longitudinal acceleration [m/s^2]');
ylabel('lateral acceleration [m/s^2]');
title('GGV Diagram 2D');





end