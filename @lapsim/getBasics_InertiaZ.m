function [Basic_values_InertiaZ]=getBasics_InertiaZ(obj,parameters,track)

e_car = parameters;

%Inertia Z +-10

InertiaZ=e_car.InertiaZ;
for n=[1 2 3]
    if n==1
        e_car.InertiaZ=InertiaZ*0.9;
    elseif n==2
        e_car.InertiaZ=InertiaZ*1; 
    elseif n==3
        e_car.InertiaZ=InertiaZ*1.1; 
    end    
    lap=obj.simulate(e_car,track);
    Basic_values_InertiaZ.laptime(n)=lap.laptime;
    Basic_values_InertiaZ.InertiaZ(n)=e_car.InertiaZ;
end



x2 = categorical({'90% InertiaZ','100% InertiaZ','110% InertiaZ'});
x2 = reordercats(x2,{'90% InertiaZ','100% InertiaZ','110% InertiaZ'});
figure('Name','Inertia Z')
b=bar(x2,Basic_values_InertiaZ.laptime);
title('Effect of Inertia Z Change at ',obj.track.name);
xtips=b.XEndPoints;
ytips=b.YEndPoints;
labels=string(b.YData);
text(xtips,ytips,labels,'HorizontalAlignment','center','VerticalAlignment','bottom');
saveFig([obj.track.name,'_effect_change_InertiaZ']);

end