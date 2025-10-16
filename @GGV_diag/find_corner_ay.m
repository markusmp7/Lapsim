function ay_corner = find_corner_ay(obj, ay, ax)
% function to find zero crossing
ax_pos = ax;
ax_neg = ax;
ax_pos(ax<0) = inf;
ax_neg(ax>0) = -inf;
[~, ax_pos_loc] = min(ax_pos);
[~, ax_neg_loc] = max(ax_neg);
ax = [ax(ax_neg_loc), ax(ax_pos_loc)];
ay = [ay(ax_neg_loc), ay(ax_pos_loc)];


% determine what to do in case of interp1 problems
% case ax is perfectly 0, no interpolation needed
if ax(1) == 0 && ax(2) == 0 && ay(1) == ay(2)
    ay_corner = ay(1);
% case no positive ax value is found, return NaN (not achievable ay state)
elseif ax(1) < 0 && ax(2) < 0
    ay_corner = NaN;
% case that zero crossing can be found
else
    ay_corner = interp1(ax, ay, 0);
end


end