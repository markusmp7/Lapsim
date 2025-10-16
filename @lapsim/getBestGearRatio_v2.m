function [Gear_Ratio_laptime]=getBestGearRatio_v2(obj,parameters)

e_car = parameters;
Gear_Ratio_laptime.track_list={'fsa_2018';'fss';'hockenheim';'hockenheim_endurance';'italy';'michigan';'zeltweg'};

for m=1:length(Gear_Ratio_laptime.track_list)
    track=char(Gear_Ratio_laptime.track_list(m));
    e_car.PowerTrain.GearRatio=10;
    for n=1:16
        lap=obj.simulate(e_car,track);
        Gear_Ratio_laptime.laptime(m,n)=lap.laptime;
        Gear_Ratio_laptime.Gear_Ratio(m,n)=e_car.PowerTrain.GearRatio;       
        e_car.PowerTrain.GearRatio=e_car.PowerTrain.GearRatio+5/15;
        e_car.PowerTrain.inertia_red = e_car.inertia_tire+e_car.inertia_rim+e_car.PowerTrain.inertia_rotor*e_car.PowerTrain.GearRatio^2;
        e_car.PowerTrain.lambda_drivetrain = 1 + (4 - sum(e_car.PowerTrain.DrivenWheels))*(e_car.inertia_rim +e_car.inertia_tire)/(e_car.tire_radius^2*e_car.Mass)+(sum(e_car.PowerTrain.DrivenWheels))*((e_car.inertia_rim +e_car.inertia_tire)/(e_car.tire_radius^2*e_car.Mass)+(e_car.PowerTrain.inertia_red)/(e_car.tire_radius^2*e_car.Mass));  
    end
    
    figure('Name','Gear Ratio');
    plot(Gear_Ratio_laptime.Gear_Ratio(m,:),Gear_Ratio_laptime.laptime(m,:),'-')
    hold on
    ylabel('laptime[s]')
    xlabel('Gear Ratio')
    legend(Gear_Ratio_laptime.track_list(m));
    hold off
end

% [numRows,~] = size(Gear_Ratio_laptime.laptime);
% 
% figure('Name','Gear Ratio');
% 
% for n=1:numRows
% plot(Gear_Ratio_laptime.Gear_Ratio(n,:),Gear_Ratio_laptime.laptime(n,:),'-')%
% hold on
% ylabel('laptime[s]')
% xlabel('Gear Ratio')
% legend(Gear_Ratio_laptime.track_list);
% [Gear_Ratio_laptime.fastest_time,Ind]=min(Gear_Ratio_laptime.laptime');
% Gear_Ratio_laptime.fastest_Gear_Ratio=Gear_Ratio_laptime.Gear_Ratio(n,Ind);
% end
% hold off

%Tab_Gear_Ratio=[Gear_Ratio_laptime.fastest_time' Gear_Ratio_laptime.fastest_Gear_Ratio']
end
