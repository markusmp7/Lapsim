function [Aero_Distr_laptime]=getBestAeroDistr(obj,parameters)


e_car = parameters;
Aero_Distr_laptime.track_list={'skidpad'};%{'fsa_2018';'fss';'hockenheim';'hockenheim_endurance';'italy';'michigan';'zeltweg'};

for m=1:length(Aero_Distr_laptime.track_list)
    track=char(Aero_Distr_laptime.track_list(m));
    e_car.Aero.Distr=0.4;
    for n=1:11
        lap=obj.simulate(e_car,track);
        Aero_Distr_laptime.laptime(m,n)=lap.laptime;
        Aero_Distr_laptime.AeroDistr(m,n)=e_car.Aero.Distr;
        
        e_car.Aero.Distr=e_car.Aero.Distr+0.3/10;
 
    end
    
    figure('Name','Aero Distribution');
    plot(Aero_Distr_laptime.AeroDistr(m,:),Aero_Distr_laptime.laptime(m,:),'-')%
    hold on
    legend(Aero_Distr_laptime.track_list(m));
    ylabel('laptime[s]')
    xlabel('Aero Distribution')
    hold off
 
end

end
