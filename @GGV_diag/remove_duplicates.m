function [ax_unique, ay_unique, vx_unique] = remove_duplicates(obj, ax, ay, vx)


data = [vx, ay];

[unique_data]  = unique(data,'rows') ;

for i = 1:size(unique_data,1)
    duplicate_indizes = unique_data(i,1)==data(:,1) & unique_data(i,2)==data(:,2);
    unique_data(i,3) = max(abs(ax(duplicate_indizes)));
end
vx_unique = unique_data(:,1);
ay_unique = unique_data(:,2);
ax_unique = unique_data(:,3);
end