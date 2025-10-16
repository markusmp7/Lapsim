function [lap] = getBALsens(obj,parameters,track)

% every parameter changed by 10% -> influence on laptime

parameters.Aero.Map = 0;

car = parameters;
lap(1) = obj.simulate(car,track);

%mass
car = parameters;
car.Mass = parameters.Mass*0.9;
lap(2) = obj.simulate(car,track);

%Power
car = parameters;
car.Engine.Power = parameters.Engine.Power*1.1;
lap(3) = obj.simulate(car,track);

%CoG
car = parameters;
car.Cog.z = parameters.Cog.z*0.9;
lap(4) = obj.simulate(car,track);

%cL
car = parameters;
car.Aero.cL = parameters.Aero.cL*1.1;
% car.Aero.cL_drson = parameters.cL_drson*1.1;
lap(5) = obj.simulate(car,track);

%cW
car = parameters;
car.Aero.cD = parameters.Aero.cD*0.9;
car.Aero.cD_drson = parameters.Aero.cD_drson*0.9;
lap(6) = obj.simulate(car,track);

%muLo
car = parameters;
car.mu_track(1,1) = parameters.mu_track(1,1)*1.1;
lap(7) = obj.simulate(car,track);

%muLa
car = parameters;
car.mu_track(1,2) = parameters.mu_track(1,2)*1.1;
lap(8) = obj.simulate(car,track);

% car = parameters;
% car.mu_track(1,2) = parameters.mu_track(1,2)*1.1;
% lap(8) = obj.simulate(car,track);
% 



laptime = [];
maxvel = [];

for i = 2:1:length(lap)
    laptime = [laptime; lap(i).laptime-lap(1).laptime];
    maxvel = [maxvel; max(lap(i).vel)*3.6-(max(lap(1).vel)*3.6)];
end

figure();
names={'Mass'; 'Power'; 'CoG Z'; 'cL'; 'cW'; 'muLo'; 'muLa'};
data = [abs(laptime)/lap(1).laptime, maxvel/(max(lap(1).vel)*3.6)];
bar(data*100);
set(gca,'xticklabel',names);
title(track.name);
ylabel('% difference');
legend('laptime','max velocity');
saveFig([track.name, '_bal_sens']);
end

