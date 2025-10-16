function lap = plot2Dsens_steering_aero(obj,parameters,track)
steps = 36;
llim = 10;
ulim = 80;

peak_width = 10;

par = parameters;
cL_peak_locations = linspace(llim,ulim,steps);
laptimes = zeros(size(cL_peak_locations));
laptime = [];
Map = cell(steps,1);

for i = 1:length(cL_peak_locations)
    Map{i} = get_aero_map(par.Aero.cL, par.Aero.cL+0.5,...
        peak_width, cL_peak_locations(i));
    par.Aero.Map = Map{i};
    lap(i) = obj.simulate(par,track);
    lap(i).displayname = sprintf('peak @%d°', cL_peak_locations(i));
    laptimes(i) = lap(i).laptime;
    write_log(sprintf('finished %d of %d laps in %s 2D sens steering aero',...
        i, steps, obj.track.name));
end


figure();
plot(cL_peak_locations,laptimes);
xlabel('cL Peak Location [° Steering Wheel Angle]');
ylabel('Lap Time [s]');
title(['Lap Time ', obj.track.name]);
saveFig(['cLA_steering_angle_', track]);

%% show details 
selected_laps = lap(1:ceil(steps/4):end);

selected_laps(1).displayname = sprintf('peak @%d°', cL_peak_locations(1));
plot_handles = selected_laps(1).plotresults();

% set pretty colormap
cmap = lines(length(selected_laps));
plot_handle_GGV = selected_laps(1).plotGGV_2D(cmap(1,:));

figure();
cLA_plot = subplot(1,1,1);
hold on;
plot(cLA_plot, selected_laps(1).vehicle.Aero.Map.delta,...
    selected_laps(1).vehicle.Aero.Map.cLA_map,...
    'Color', cmap(1,:),...
    'DisplayName', selected_laps(1).displayname);
xlabel('Steering Wheel Angle [°]');
ylabel('cLA [m^2]');


for i = 2:length(selected_laps)
    selected_laps(i).plotresults(plot_handles);
    
    % plot cLA 
    selected_laps(i).plotGGV_2D(cmap(i,:), plot_handle_GGV);
    plot(cLA_plot, selected_laps(i).vehicle.Aero.Map.delta,...
    selected_laps(i).vehicle.Aero.Map.cLA_map,...
    'Color', cmap(i,:),...
    'DisplayName', selected_laps(i).displayname);
end
legend(cLA_plot)
xlim(cLA_plot, [0 80]);
title(cLA_plot, 'cLA - Steering Angle Map');
saveFig(['cLA_plot_', track], cLA_plot.Parent);
saveFig(['GGV_plot_', track], plot_handle_GGV.Parent);
if nargout == 0
   lap = []; 
end
end