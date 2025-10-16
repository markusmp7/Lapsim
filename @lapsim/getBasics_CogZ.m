function [Basic_values_CogZ]=getBasics_CogZ(obj,parameters,track)

e_car = parameters;

%Cog Z +-10

CogZ=e_car.Cog.z;
for n=[1 2 3]
    if n==1
        e_car.Cog.z=CogZ*0.9;
    elseif n==2
        e_car.Cog.z=CogZ*1; 
    elseif n==3
        e_car.Cog.z=CogZ*1.1; 
    end    
    lap=obj.simulate(e_car,track);
    Basic_values_CogZ.laptime(n)=lap.laptime;
    Basic_values_CogZ.CogZ(n)=e_car.Cog.z;
end

x3 = categorical({'90% Cog.z','100% Cog.z','110% Cog.z'});
x3 = reordercats(x3,{'90% Cog.z','100% Cog.z','110% Cog.z'});
figure('Name','Cog z')
c=bar(x3,Basic_values_CogZ.laptime);
title('Effect of Center of Gravity Z Change at ',obj.track.name);
xtips=c.XEndPoints;
ytips=c.YEndPoints;
labels=string(c.YData);
text(xtips,ytips,labels,'HorizontalAlignment','center','VerticalAlignment','bottom');
saveFig([obj.track.name,'_effect_change_Cog_Z']);
end