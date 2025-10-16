function [] = compareData(obj,ind,mesdata)
clf;
mesdata.vel = mesdata.vel/3.6;
mesdata.ay = mesdata.ay*9.81;
mesdata.ax = mesdata.ax*9.81;
obj.s = cumsum(obj.track.u);

gg_ind_s = obj.vel(ind)>obj.ggV_drson.v-2 & obj.vel(ind)<= obj.ggV_drson.v;
gg_ind_l = obj.ggV_drson.v==max(obj.ggV_drson.v(gg_ind_s))+2;

%             subplot(2,2,1);

hold on;
s_common = linspace(obj.s(1),obj.s(end),1000);
mesdata.s = linspace(obj.s(1),obj.s(end),numel(mesdata.vel));

plot(s_common,interp1(obj.s,obj.vel,s_common,'linear'),'red');
plot(s_common,interp1(mesdata.s,mesdata.vel,s_common,'linear'),'blue');


scatter(obj.s(ind),obj.vel(ind),'red');
scatter(obj.s(ind),interp1(mesdata.s,mesdata.vel,obj.s(ind),'pchip'),'blue');


subplot(2,2,3);
scatter(obj.ggV_drson.ax(gg_ind_s),obj.ggV_drson.ay(gg_ind_s),'black');
hold on;
scatter(obj.ggV_drson.ax(gg_ind_l),obj.ggV_drson.ay(gg_ind_l),'black');
scatter(obj.ax(ind),obj.ay(ind),'red');
scatter(interp1(mesdata.s,mesdata.ax,s_raw(ind)),interp1(mesdata.s,mesdata.ay,s_raw(ind)),'blue');
ylim([-30 30]);
xlim([-30 20]);

subplot(2,2,2);
scatter(obj.track.x,obj.track.y,'black');
hold on;
scatter(obj.track.x(ind),obj.track.y(ind),'yellow');
end