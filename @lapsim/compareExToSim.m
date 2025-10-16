function [lap] = compareExToSim(obj, ex,limits,parameters)
tankia = parameters;
figure();

if limits(2) == inf
    limits(2) = numel(ex.speed);
end

track = racetrack(ex.track(limits(1):limits(2),1),ex.track(limits(1):limits(2),2));


%% simulation
ex.Time = ex.Time(limits(1):limits(2));
ex.speed = ex.speed(limits(1):limits(2));
ex.accy = ex.accy(limits(1):limits(2));
ex.accx = ex.accx(limits(1):limits(2));


lap = obj.simulate(tankia,track);
disp(['Simulated Laptime: ' num2str(lap.laptime)]);

disp(['Real Laptime: ' num2str(ex.Time(end)-ex.Time(1))]);
end