function [lap] = plot3Dsens_cL_Mass(obj,parameters,track)
cL = [];
mass = [];
lim_mass = [160,200];
lim_cL = [3,6];
steps = 10;
laptime = [];
ind =0;
energy = [];
par = parameters;
for i = linspace(lim_mass(1),lim_mass(2),steps)
    for j = linspace(lim_cL(1),lim_cL(2),steps)
        ind = ind+1;
        par.Aero.cL = j;
        par.Mass = i + 70;
        lap(ind) = obj.simulate(par,track);
        cL = [cL;j];
        mass = [mass;i];
        laptime = [laptime; lap(ind).laptime];
        en = lap(ind).energy_consumption_data.energy_consumed_kwh;
        energy = [energy; en];
        write_log(sprintf('finished %d of %d laps in %s',...
            ind, steps*steps, obj.track.name));
    end
end

figure();
[xi,yi] = meshgrid(lim_cL(1):0.01:lim_cL(2),...
    lim_mass(1):0.01:lim_mass(2));
F = scatteredInterpolant(cL,mass,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('cL');
ylabel('Car Mass');
title(['Laptime - ', obj.track.name]);
saveFig([track, '_aero_cl_mass_laptime']);


figure();
[xi,yi] = meshgrid(lim_cL(1):0.01:lim_cL(2),...
    lim_mass(1):0.01:lim_mass(2));
F = scatteredInterpolant(cL,mass,energy);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('cL');
ylabel('Car Mass');
title(['Energy - ', obj.track.name]);
saveFig([track, '_aero_cl_mass_energy']);

if nargout == 0
    lap = [];
end
end