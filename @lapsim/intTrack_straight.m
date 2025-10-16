function [v,a] = intTrack_straight(obj,s,ggv)
%INTTRACK integration along a straight
%   ggv...  ax, ay, vx nodes
%   s...    track segments (e.g. 0:steps:75 for accel)

% initialize velocity vector as infinty
v       = zeros(numel(s),1);

v(1) = 1;

for kk = 2:numel(s)
    a_y(kk) = 0;
    a_x(kk) = abs(ggv.Int(a_y(kk-1),v(kk-1))); % LOOKUP SHOULD NOT RETURN NEGATIVE VALUES!
    
    v_tmp(kk) = v(kk-1) + (s(kk)-s(kk-1))/v(kk-1)*a_x(kk-1); %could be wrong
    
    v(kk) = v_tmp(kk);
    
end
a_x(numel(v)) = 0;


v(v>max(ggv.v)) = max(ggv.v);

a.ax = [a_x'];
a.ay = a_y;
end