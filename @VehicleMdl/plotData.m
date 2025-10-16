function data = plotData(obj,vx,delta,beta,SR)

figure();
input = combvec(vx,beta,delta,SR)';
data = obj.get4D_YMD(input);

subplot(2,3,1);
scatter(data.SA(:,1),data.Fy(:,1));
hold on;
[SA,Fy] = obj.getTirecompare(data.Fz(:,1),data.delta(:,1));
plot(SA,Fy);
ylim([-3000 3000]);
xlim([-10 10]);


subplot(2,3,2);
scatter(data.SA(:,2),data.Fy(:,2));
hold on;
[SA,Fy] = obj.getTirecompare(data.Fz(:,2),data.delta(:,2));
plot(SA,Fy);
ylim([-3000 3000]);
xlim([-10 10]);

subplot(2,3,4);
scatter(data.SA(:,3),data.Fy(:,3));
hold on;
[SA,Fy] = obj.getTirecompare(data.Fz(:,3),data.delta(:,3));
plot(SA,Fy);
ylim([-3000 3000]);
xlim([-10 10]);
s1 = 'ay = ';
s2 = num2str(data.ay);
s3 = ' - ym = ';
s4 = num2str(data.psi_dotdot*150);
titel = strcat(s1,s2,s3,s4);
title(titel);

subplot(2,3,5);
scatter(data.SA(:,4),data.Fy(:,4));
hold on;
[SA,Fy] = obj.getTirecompare(data.Fz(:,4),data.delta(:,4));
plot(SA,Fy);
ylim([-3000 3000]);
xlim([-10 10]);
s1 = 'beta = ';
s2 = num2str(beta);
s3 = ' - delta = ';
s4 = num2str(delta);
titel = strcat(s1,s2,s3,s4);
title(titel);

subplot(2,3,3);
obj.plotYMD(vx);
scatter(data.ay,data.psi_dotdot*obj.InertiaZ);
end