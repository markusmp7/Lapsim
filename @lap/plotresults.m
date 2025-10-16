function plot_handles = plotresults(obj, plot_handles, color)
if ~exist('plot_handles', 'var')
    figure();
    plot_handles.vel_plot = subplot(2,4,1:3);
    hold on
    box on
    plot_handles.power_plot = subplot(2,4,5:6);
    hold on
    box on
    ha = subplot(2,4,7:8);
    pos = get(ha,'Position');
    un = get(ha,'Units');
    delete(ha)
    plot_handles.data_table = uitable('Units',un,'Position',pos);
    plot_handles.track_plot = subplot(2,4,4);
    axis equal
    hold on
    box on
end

if ~exist('color', 'var')
    colors = lines(length(plot_handles.vel_plot.Children)+1);
    color = colors(end,:);
end


track = obj.track;
vel = obj.vel*3.6;
ay = obj.ay;
power = (obj.energy_consumption_data.power_recuperating + obj.energy_consumption_data.power_consuming);
%% 3D Track Map
scatter3(plot_handles.track_plot, track.x,track.y,track.z,[],[0,0,0])
title('3D Track Map')

%% velocity plot
plot(plot_handles.vel_plot, track.dist,vel,...
    'DisplayName', obj.displayname,...
    'Color', color);
xlim(plot_handles.vel_plot, [0 track.dist(end)]);
title(plot_handles.vel_plot, 'Velocity')
ylabel(plot_handles.vel_plot, 'Velocity in kmh')
legend(plot_handles.vel_plot);

% %% lateral acceleration plot
% plot(plot_handles.power_plot, track.dist, ay, 'DisplayName', obj.displayname)
% xlim(plot_handles.power_plot, [0 track.dist(end)]);
% title(plot_handles.power_plot, 'Lateral Acceleration')
% ylabel(plot_handles.power_plot, 'Acceleration [m/s^2]')
% legend(plot_handles.power_plot);

%% power plot
plot(plot_handles.power_plot, track.dist, power,...
    'DisplayName', obj.displayname,...
    'Color', color)
xlim(plot_handles.power_plot, [0 track.dist(end)]);
title(plot_handles.power_plot, 'Power')
xlabel(plot_handles.power_plot,'Distance in meters')
ylabel(plot_handles.power_plot,'Power [kW]')
legend(plot_handles.power_plot);

%% table
if isempty(plot_handles.data_table.Data)
    plot_handles.data_table.Data = table2cell(obj.summary)';
    plot_handles.data_table.ColumnName = obj.summary.Properties.RowNames;
    plot_handles.data_table.RowName = obj.summary.Properties.VariableDescriptions;
else
    plot_handles.data_table.Data = [plot_handles.data_table.Data, table2cell(obj.summary)'];
    plot_handles.data_table.ColumnName = [plot_handles.data_table.ColumnName; obj.summary.Properties.RowNames];
    plot_handles.data_table.RowName = obj.summary.Properties.VariableDescriptions;
end


disp(plot_handles.data_table.Data);
% new_table = vertcat
end

