function [v,k_not_int,v_not_int] = get_maxV_show(obj,k)
% k is corner curvature (1/r) [1/meter]
% assumption: a_y = v^2 / r -> k = a_y/v^2
% interp1(ay./v.^2 , v , k);
v1 = [];
ay1 = [];

vx_unique = unique(obj.v);

for i = 1:numel(vx_unique)
    v1 = [v1; vx_unique(i)];
    ind = obj.v==vx_unique(i);
    ayofv = obj.ay(ind);
    ay1 = [ay1; max(ayofv)];
end

v = interp1(ay1./v1.^2,v1,k);
v(isnan(v))= max(v);

k_not_int = ay1./v1.^2;
v_not_int = v1;

end