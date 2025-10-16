function plot_SoC_distance_target(obj)
%PLOT_SOC_DISTANCE_TARGET Summary of this function goes here
%   Detailed explanation goes here

dist = obj.distance;
soc_start = obj.soc_start;
soc_end = obj.soc_end;
n = 100;
x = linspace(0,dist,n);
y = linspace(soc_start,soc_end,n);

plot(x,y);
title 'Energy strategy SoC target';
end

