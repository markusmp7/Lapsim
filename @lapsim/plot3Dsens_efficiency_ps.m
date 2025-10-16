function [lap] = plot3Dsens_efficiency_ps(obj,parameters,track,comment)

% power vs. mass

akku_llim = 20000;
akku_ulim = 80000;

eff_llim = 0.2;
eff_ulim = 1;

par = parameters;
akku_limit = [];
efficiency = [];
ind = 0;
laptime = [];
akku_size = [];
steps = 5;

for i = linspace(akku_llim,akku_ulim,steps)
    for j = linspace(eff_llim,eff_ulim,steps)
        ind = ind +1;
        par.Engine.efficiency_laden = j;
        par.Engine.akku_limit = i;
        lap(ind) = obj.simulate(par,track);
        akku_limit = [akku_limit;i];
        efficiency = [efficiency;j];
        laptime = [laptime; lap(ind).laptime];
        akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
    end
end

% figure();
% [xi,yi] = meshgrid(linspace(akku_llim,akku_ulim,100),linspace(eff_llim,eff_ulim,100));
% F = scatteredInterpolant(akku_limit,efficiency,laptime);
% zi = F(xi,yi);
% contourf(xi,yi,zi,'ShowText','on');
% 
% xlabel('Akku Limit [kW]');
% ylabel('Recuperating Efficiency [-]');
% zlabel('laptime');
% title(track.name);
% saveFig([track.name, '_efficiency_vs_ps_laptime_',comment]);


figure();
[xi,yi] = meshgrid(linspace(akku_llim,akku_ulim,100),linspace(eff_llim,eff_ulim,100));
F = scatteredInterpolant(akku_limit,efficiency,akku_size);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Akku Limit [kW]');
ylabel('Recuperating Efficiency [-]');
zlabel('laptime');
title([track.name, ' - Akku Limit vs. Recuperating Efficiency']);
saveFig([track.name, '_efficiency_vs_ps_akku_size_',comment]);

end