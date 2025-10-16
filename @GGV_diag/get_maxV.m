function v = get_maxV(obj,k)
% k is corner curvature (1/r) [1/meter]
% assumption: a_y = v^2 / r -> k = a_y/v^2
% interp1(ay./v.^2 , v , k);

vx_unique = unique(obj.v);

% iterate through each vx
for i = 1:numel(vx_unique)
    ind = obj.v==vx_unique(i);
    ax_v = obj.ax(ind);
    ay_v = obj.ay(ind);
    ay(i) = find_corner_ay(obj, ay_v, ax_v);
    vx(i) = vx_unique(i);
end

% ay(isnan(ay)) = max(ay);
isnan_ay = isnan(ay);
ay(isnan_ay) = [];
vx(isnan_ay) = [];
v = interp1(ay./vx.^2,vx,k);
v(isnan(v))= max(v);
end