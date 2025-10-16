function [Gear_Ratio_laptime]=getGearRatio_new(obj,parameters)

e_car = parameters;
Gear_Ratio_laptime.track_list={'fsa'};%;'fsa_2018'};%;'fss';'hockenheim';'hockenheim_endurance';'italy';'michigan';'zeltweg'};
length(Gear_Ratio_laptime.track_list);

for m=1:length(Gear_Ratio_laptime.track_list)
    track=char(Gear_Ratio_laptime.track_list(m));
    e_car.PowerTrain.GearRatio=10;
    for n=1:3
        lap=obj.simulate(e_car,track);
        Gear_Ratio_laptime.laptime(m,n)=lap.laptime;
        Gear_Ratio_laptime.Weight_Distr(m,n)=e_car.WeightDistr;
        
        e_car.PowerTrain.GearRatio=e_car.PowerTrain.GearRatio+1;
 
    end
 
end

[numRows,numCols] = size(Gear_Ratio_laptime.laptime);

for n=1:numRows
plot(Gear_Ratio_laptime.Weight_Distr(n,:),Gear_Ratio_laptime.laptime(n,:),'x')%
hold on
[Gear_Ratio_laptime.fastest_time,Ind]=min(Gear_Ratio_laptime.laptime');
Gear_Ratio_laptime.fastest_Weight_Distr=Gear_Ratio_laptime.Weight_Distr(n,Ind);
end
hold off

end
