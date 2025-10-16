function [] = plotEllipsen(obj,ind)
clf;
obj.s = cumsum(obj.track.u);

gg_ind_s = obj.vel(ind)>obj.ggV_drson.v-2 & obj.vel(ind)<= obj.ggV_drson.v;
gg_ind_l = obj.ggV_drson.v==max(obj.ggV_drson.v(gg_ind_s))+2;

subplot(2,2,1);

hold on;
s_common = linspace(obj.s(1),obj.s(end),1000);

plot(obj.s,obj.vel,'red');
scatter(obj.s(ind),obj.vel(ind),'red');

subplot(2,2,2);
plot(obj.s,obj.ay,'red');
hold on;
scatter(obj.s(ind),obj.ay(ind),'red');

subplot(2,2,3);
scatter(obj.ggV_drson.ax(gg_ind_s),obj.ggV_drson.ay(gg_ind_s),'black');
hold on;
scatter(obj.ggV_drson.ax(gg_ind_l),obj.ggV_drson.ay(gg_ind_l),'black');
scatter(obj.ax(ind),obj.ay(ind),'red');
ylim([-30 30]);
xlim([-30 20]);

subplot(2,2,4);
scatter(obj.track.x,obj.track.y,'black');
hold on;
scatter(obj.track.x(ind),obj.track.y(ind),'yellow');
end