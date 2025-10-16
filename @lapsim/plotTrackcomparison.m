function [laptime,names] = plotTrackcomparison(obj,parameters1,parameters2,tracks)
laptime = [];
for i = 1:1:numel(tracks)
    lap1 = obj.simulate(parameters1,tracks(i));
    lap2 = obj.simulate(parameters2,tracks(i));
    laptime = [laptime; lap1.laptime,lap2.laptime];
    names{i} = tracks(i).name;
end
bar(laptime);
set(gca,'xticklabel',names);
ylabel('Laptime [t]');
end