function [SA,Fy] = getTirecompare(obj,Fz,delta)

SR = 0;
SA = linspace(-10,10,30);
SA = SA';
%                 SA = deg2rad(SA);
[FxT,FyT,Mz] = obj.tire.gForces(Fz*ones(numel(SA),1),SA,zeros(numel(SA),1),zeros(numel(SA),1),obj.mu_track,55);
% Mirror LHS Tire forces
% Fy = sin(delta) .* FxT + cos(delta) .* FyT;
Fy = FyT;
%                 SA = rad2deg(SA);
end