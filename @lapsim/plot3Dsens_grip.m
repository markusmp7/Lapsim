function [lap] = plot3Dsens_grip(obj,parameters,track)

% power vs. mass

mux = [];
muy = [];
lim_mux = [1,2.5];
lim_muy = [1,2.5];
steps = 10;
laptime = [];
ind =0;
par = parameters;

for i = linspace(lim_mux(1),lim_mux(2),steps)
    for j = linspace(lim_muy(1),lim_muy(2),steps)
        ind = ind+1;
        par.Aero.cL = j;
        par.Aero.cD = i;
        par.mu_track = [i,j];
        
        lap(ind) = obj.simulate(par,track);
        mux = [mux;i];
        muy = [muy;j];
        laptime = [laptime; lap(ind).laptime];
        write_log(sprintf('finished %d of %d laps in %s',...
            ind, steps*steps, obj.track.name));
    end
end

figure();
[xi,yi] = meshgrid(lim_mux(1):0.01:lim_mux(2),...
    lim_muy(1):0.01:lim_muy(2));
F = scatteredInterpolant(mux,muy,laptime);
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Mu X [-]');
ylabel('Mu Y [-]');
title(['Laptime - ', obj.track.name]);
saveFig([track, '_sens_grip_mux_muy_laptime']);
end