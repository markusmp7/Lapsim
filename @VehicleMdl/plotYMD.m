function out = plotYMD(obj,vel,colorc,colors)
%             figure();
switch nargin
    case 2
        colorc = 'red';
        colors = 'blue';
    case 3
        colors = colorc;
end
obj.options.waitbar = 'off';
ymd.vx = [];
ymd.a_x = [];
ymd.a_y = [];
ymd.psi_dotdot = [];
betalim = 4;
deltalim = 30;
number = 31;
steps = 100;
data = [];
for beta = linspace(-betalim,betalim,number)
    vx = vel;
    %     beta = linspace(-5,5,31);
    delta = linspace(-deltalim,deltalim,steps);
    SR = 0;
    input = combvec(vx,beta,delta,SR)';
    out = obj.get4D_YMD(input);
    vx = out.vx;
    a_x = out.ax;
    a_y = out.ay;
    psi_dotdot = out.psi_dotdot;
    ymd.vx = [ymd.vx; vx];
    ymd.a_x = [ymd.a_x; a_x];
    ymd.a_y = [ymd.a_y; a_y];
    ymd.psi_dotdot = [ymd.psi_dotdot; psi_dotdot];
    ayt = linspace(min(a_y),max(a_y),100);
    plot(ayt,interp1(a_y,psi_dotdot,ayt)*obj.InertiaZ,colors);
    hold on;
end

for delta = linspace(-deltalim,deltalim,number)
    vx = vel;
    beta = linspace(-betalim,betalim,steps);
    %     delta = linspace(-5,5,31);
    SR = 0;
    input = combvec(vx,beta,delta,SR)';
    out = obj.get4D_YMD(input);
    vx = out.vx;
    a_x = out.ax;
    a_y = out.ay;
    psi_dotdot = out.psi_dotdot;
    ymd.vx = [ymd.vx; vx];
    ymd.a_x = [ymd.a_x; a_x];
    ymd.a_y = [ymd.a_y; a_y];
    ymd.psi_dotdot = [ymd.psi_dotdot; psi_dotdot];
    ayt = linspace(min(a_y),max(a_y),100);
    plot(ayt,interp1(a_y,psi_dotdot,ayt)*obj.InertiaZ,colorc);
    hold on;
end
ylabel('Yaw Moment [Nm]');
xlabel('Lateral Acceleration [m/s^2]');
grid minor;

end