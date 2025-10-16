function [Basic_values_Mass]=getBasics_Mass(obj,parameters,track)

e_car = parameters;

% Mass_car +-10%
Mass=e_car.Mass;
for n=[1 2 3]
    if n==1
        e_car.Mass=Mass*0.9;
    elseif n==2
        e_car.Mass=Mass*1; 
    elseif n==3
        e_car.Mass=Mass*1.1; 
    end    
    lap=obj.simulate(e_car,track);
    Basic_values_Mass.laptime(n)=lap.laptime;
    Basic_values_Mass.Mass(n)=e_car.Mass;
end
    

x1 = categorical({'90% Car Mass','100% Car Mass','110% Car Mass'});
x1 = reordercats(x1,{'90% Car Mass','100% Car Mass','110% Car Mass'});

figure('Name','Mass')
a=bar(x1,Basic_values_Mass.laptime);
title('Effect of Mass Change at ',obj.track.name);
xtips=a.XEndPoints;
ytips=a.YEndPoints;
labels=string(a.YData);
text(xtips,ytips,labels,'HorizontalAlignment','center','VerticalAlignment','bottom');
saveFig([obj.track.name,'_effect_change_mass']);

end