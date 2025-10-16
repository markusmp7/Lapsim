%% plotGGV_2D
% plots 2D ggv diag,
% could theoretically be part of @GGV_diag

function plot_handle = plotGGV_2D(obj,color, plot_handle)
n_vx_steps = 4;
max_vx = 100/3.6;
vx_available = unique(obj.raw4DYMD.vx);
vx_available = vx_available(vx_available<max_vx);
vx_in = vx_available(round(linspace(1,length(vx_available),n_vx_steps)));


if ~exist('plot_handle','var')
   figure
   plot_handle = subplot(1,1,1);
   hold on
end

axf = obj.GGV_FWD.ax;
ayf = obj.GGV_FWD.ay;
vxf = obj.GGV_FWD.v;


axr = obj.GGV_BWD.ax;
ayr = obj.GGV_BWD.ay;
vxr = obj.GGV_BWD.v;

n = 20;

for i = 1:numel(vx_in)
    ind_f = vxf ==vx_in(i);
    if ~any(ind_f)
        break
    end
    
    ind_r = vxr ==vx_in(i);
    if ~any(ind_r)
        break
    end
    
    %% plot forward points
    axt_f = axf(ind_f);
    ayt_f = ayf(ind_f);
    points_f = uniquetol([axt_f, ayt_f],0.01,'ByRows',true);
    points_f = sortrows(points_f,2);
    ayi_f = linspace(points_f(1,2),max(ayt_f),n);
    axi_f = interp1(points_f(:,2),points_f(:,1),ayi_f);

    plot(plot_handle, ayi_f,axi_f,'color',color);
    plot(plot_handle, -ayi_f,axi_f,'color',color);
    
    %% plot rearward points
    axt_r = axr(ind_r);
    ayt_r = ayr(ind_r);
    points_r = uniquetol([axt_r, ayt_r],0.01,'ByRows',true);
    points_r = sortrows(points_r,1);
    axi_r = linspace(points_r(1,1),max(axt_r),n);
    ayi_r = interp1(points_r(:,1),points_r(:,2),axi_r);

    plot(plot_handle, ayi_r,-axi_r,'color',color);
    plot(plot_handle, -ayi_r,-axi_r,'color',color);

    %% plot connecting points
    x_ay_positiv = [ayi_r(1), ayi_f(end)];
    y_ay_positiv = [-axi_r(1), axi_f(end)];
    plot(plot_handle, x_ay_positiv, y_ay_positiv, 'color', color);
    
    x_ay_negativ = [-ayi_r(1), -ayi_f(end)];
    y_ay_negativ = [-axi_r(1), axi_f(end)];
    last_plot = plot(plot_handle, x_ay_negativ, y_ay_negativ, 'color', color);
end
title(plot_handle, 'GGV Plot');
last_plot.DisplayName = obj.displayname;
last_plot.Tag = 'show_in_legend';

legend_objects = findobj('Tag','show_in_legend');
legend(plot_handle, legend_objects);
xlabel(plot_handle, 'Lateral Acceleration [m/s^2]');
ylabel(plot_handle, 'Longitudinal Acceleration [m/s^2]');
end