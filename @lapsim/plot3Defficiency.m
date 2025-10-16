function [lap] = plot3Defficiency(obj,parameters,track)

% power vs. mass

par = parameters;
efficiency_laden = [];
efficiency_entladen = [];
ind = 0;
laptime = [];
akku_size = [];
el_llim = 0.7;
el_ulim = 1;
enl_llim = 0.7;
enl_ulim = 1;

for i = linspace(el_llim,el_ulim,5)
    for j = linspace(enl_llim,enl_ulim,5)
        ind = ind +1;
        par.Engine.efficiency_laden = i;
        par.Engine.efficiency_entladen = j;
        lap(ind) = obj.simulate(par,track);
        efficiency_laden = [efficiency_laden;i];
        efficiency_entladen = [efficiency_entladen;j];
        laptime = [laptime; lap(ind).laptime];
        akku_size = [akku_size; lap(ind).energy_consumption_data.energy_total_needed_kwh];
    end
end

%% laptime
figure();
[xi,yi] = meshgrid(linspace(el_llim,el_ulim, 100),linspace(enl_llim, enl_ulim, 100));
F = scatteredInterpolant(efficiency_laden,efficiency_entladen,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Efficiency Laden');
ylabel('Efficiency Entladen');
zlabel('laptime');
title([track.name, ' - Power vs. Recuperating Efficiency - Laptime']);
saveFig([inputname(3), '_efficiency_laptime']);


%% akku size
figure();
[xi,yi] = meshgrid(linspace(el_llim,el_ulim, 100),linspace(enl_llim, enl_ulim, 100));
F = scatteredInterpolant(efficiency_laden,efficiency_entladen,akku_size);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Efficiency Laden');
ylabel('Efficiency Entladen');
zlabel('Akku Size');
title([track.name, ' - Power vs. Recuperating Efficiency - Akku Size']);
saveFig([inputname(3), '_efficiency_akku_size']);

end