function [lap] = Endurance_plot3Dsens_cL_cD(obj,parameters,track,dist,sim)
cL = [];
cD = [];
lim_cD = [1,2];
lim_cL = [3,6];
steps = 10;
laptime = [];
ind =0;
energy = [];
par = parameters;

track1 = track;
targets_soc = [100,10];
targets_akkutemp = [10,60];
distance = dist;

for i = linspace(lim_cD(1),lim_cD(2),steps)
    for j = linspace(lim_cL(1),lim_cL(2),steps)
        ind = ind+1;
        par.Aero.cL = j;
        par.Aero.cD = i;
        
        EMS1 = EnergyManagmentSystem(sim,par,track1,targets_soc,targets_akkutemp);
        EMS1.initialise_parameters(distance);
        EMS1.optimize_soc(30); 
        
        par.PowerTrain.max_velocity = EMS1.data.simulation.vmax/3.6;
        
        lap(ind) = obj.simulate(par,track);
        cL = [cL;j];
        cD = [cD;i];
        laptime = [laptime; lap(ind).laptime];
        en = lap(ind).energy_consumption_data.energy_consumed_kwh;
        energy = [energy; en];
        write_log(sprintf('finished %d of %d laps in %s',...
            ind, steps*steps, obj.track.name));
    end
end

figure();
[xi,yi] = meshgrid(lim_cL(1):0.01:lim_cL(2),...
    lim_cD(1):0.01:lim_cD(2));
F = scatteredInterpolant(cL,cD,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('cL');
ylabel('cD');
title(['Laptime - ', obj.track.name]);
saveFig([track, '_aero_cd_cl_laptime']);


figure();
[xi,yi] = meshgrid(lim_cL(1):0.01:lim_cL(2),...
    lim_cD(1):0.01:lim_cD(2));
F = scatteredInterpolant(cL,cD,energy);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('cL');
ylabel('cD');
title(['Energy - ', obj.track.name]);
saveFig([track, '_aero_cd_cl_energy']);

if nargout == 0
    lap = [];
end
end