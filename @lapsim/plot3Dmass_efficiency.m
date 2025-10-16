function [lap] = plot3Dmass_efficiency(obj,parameters,track)

% power vs. mass

par = parameters;
efficiency = [];
mass = [];
ind = 0;
laptime = [];
akku_size = [];
e_llim = 0.7;
e_ulim = 1;
m_llim = 150;
m_ulim = 200;

for i = linspace(e_llim,e_ulim,5)
    for j = linspace(m_llim,m_ulim,5)
        ind = ind +1;
        par.Mass = j+80;
        par.Engine.efficiency_laden = i;
        par.Engine.efficiency_entladen = i;
        lap(ind) = obj.simulate(par,track);
        efficiency = [efficiency;i];
        mass = [mass;j];
        laptime = [laptime; lap(ind).laptime];
        akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
    end
end

%% laptime
figure();
[xi,yi] = meshgrid(linspace(e_llim,e_ulim, 100),linspace(m_llim, m_ulim, 100));
F = scatteredInterpolant(efficiency,mass,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Efficiency Recuperating and Power [-]');
ylabel('Mass Car w/o Driver [kg]');
title([inputname(3), ' Mass vs. Efficiency - Laptime']);
saveFig([inputname(3), '_mass_vs_ps_laptime']);


%% akku size
figure();
[xi,yi] = meshgrid(linspace(e_llim,e_ulim, 100),linspace(m_llim, m_ulim, 100));
F = scatteredInterpolant(efficiency,mass,akku_size);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Efficiency Recuperating and Power [-]');
ylabel('Mass Car w/o Driver [kg]');
title([track.name, ' - Mass vs. Efficiency - Akku Size']);
saveFig([inputname(3), '_mass_vs_ps_akku_size']);



% % cL vs. cW
% par = parameters;
% cL = [];
% cW = [];
% laptime = [];
% for i = linspace(1,2,10)
%     for j = linspace(3,5,10)
%         ind = ind+1;
%         par.Aero.cL = j;
%         par.Aero.cW = i;
%         lap(ind) = obj.simulate(par,track);
%         cL = [cL;j];
%         cW = [cW;i];
%         laptime = [laptime; lap(ind).laptime];
%     end
% end
% 
% figure();
% [xi,yi] = meshgrid(3:0.01:5,1:0.01:2);
% F = scatteredInterpolant(cL,cW,laptime);
% zi = F(xi,yi);
% contourf(xi,yi,zi,'ShowText','on');
% 
% xlabel('cL');
% ylabel('cD');
% zlabel('laptime');
% title(inputname(3));
% saveFig([inputname(3), '_cw_vs_cl']);
end