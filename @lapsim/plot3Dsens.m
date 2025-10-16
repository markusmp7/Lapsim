function [lap] = plot3Dsens_grip(obj,parameters,track)

% power vs. mass

par = parameters;
ps = [];
mass = [];
ind = 0;
laptime = [];
for i = linspace(55,110,5)
    for j = linspace(150,220,5)
        ind = ind +1;
        par.Mass = j+80;
        par.Engine.Power = i;
        lap(ind) = obj.simulate(par,track);
        ps = [ps;i];
        mass = [mass;j];
        laptime = [laptime; lap(ind).laptime];
    end
end

figure();
[xi,yi] = meshgrid(55:1:110,150:1:220);
F = scatteredInterpolant(ps,mass,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('PS');
ylabel('Masse');
zlabel('laptime');
title(inputname(3));
saveFig([inputname(3), '_mass_vs_ps']);

% cL vs. cW
par = parameters;
cL = [];
cW = [];
laptime = [];
for i = linspace(1,2,10)
    for j = linspace(3,5,10)
        ind = ind+1;
        par.Aero.cL = j;
        par.Aero.cW = i;
        lap(ind) = obj.simulate(par,track);
        cL = [cL;j];
        cW = [cW;i];
        laptime = [laptime; lap(ind).laptime];
    end
end

figure();
[xi,yi] = meshgrid(3:0.01:5,1:0.01:2);
F = scatteredInterpolant(cL,cW,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('cL');
ylabel('cD');
zlabel('laptime');
title(inputname(3));
saveFig([inputname(3), '_cw_vs_cl']);
end