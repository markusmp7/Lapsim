function [Weight_Distr_laptime]=getBestWeightDistr(obj,parameters)

e_car = parameters;
Weight_Distr_laptime.track_list={'fsa';'fss';'hockenheim';'italy'};

for m=1:length(Weight_Distr_laptime.track_list)
    track=char(Weight_Distr_laptime.track_list(m));
    e_car.WeightDistr=0.5;
    for n=1:11
        lap=obj.simulate(e_car,track);
        Weight_Distr_laptime.laptime(m,n)=lap.laptime;
        Weight_Distr_laptime.Weight_Distr(m,n)=e_car.WeightDistr;
        
        e_car.WeightDistr=e_car.WeightDistr+0.1/10;
 
    end
    
    figure('Name','Weight Distribution');
    plot(Weight_Distr_laptime.Weight_Distr(m,:),Weight_Distr_laptime.laptime(m,:),'-')%
    hold on
    legend(Weight_Distr_laptime.track_list(m));
    ylabel('laptime[s]')
    xlabel('Weight Distribution')
    hold off
 
end

% [numRows,~] = size(Weight_Distr_laptime.laptime);
% figure('Name','Weight Distribution');
% for n=1:numRows
% plot(Weight_Distr_laptime.Weight_Distr(n,:),Weight_Distr_laptime.laptime(n,:),'-')%
% hold on
% legend(Weight_Distr_laptime.track_list);
% ylabel('laptime[s]')
% xlabel('Weight Distribution')
% [Weight_Distr_laptime.fastest_time,Ind]=min(Weight_Distr_laptime.laptime');
% Weight_Distr_laptime.fastest_Weight_Distr=Weight_Distr_laptime.Weight_Distr(n,Ind);
% end
% hold off

%Tab_Weight_Distr=[Weight_Distr_laptime.fastest_time' Weight_Distr_laptime.fastest_Weight_Distr']
end
