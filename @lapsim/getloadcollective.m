function [Load_Collective]=getloadcollective(obj,parameters,track)

e_car = parameters;
lap=obj.simulate(e_car,track);

%___________________Radaufstandskraft____________________________
Load_Collective.Fz_Collective = [lap.data.tire.Fz.Fz_FL lap.data.tire.Fz.Fz_FR lap.data.tire.Fz.Fz_RL lap.data.tire.Fz.Fz_RR lap.data.motor.rpm lap.time_seg];
Load_Collective.Fz_Collective(isnan(Load_Collective.Fz_Collective))=0;
Load_Collective.Fz_Collective(Load_Collective.Fz_Collective<0)=0;

Weight_percentage = [lap.data.tire.Fz.Fz_FL lap.data.tire.Fz.Fz_FR lap.data.tire.Fz.Fz_RL lap.data.tire.Fz.Fz_RR]./(lap.data.tire.Fz.Fz_RR+lap.data.tire.Fz.Fz_RL+lap.data.tire.Fz.Fz_FR+lap.data.tire.Fz.Fz_FL);
Weight_percentage(isnan(Weight_percentage))=0;

for n=1:(length(Load_Collective.Fz_Collective(:,5))-1)
    if Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(2)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(2);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(3)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(3);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(4)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(4);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(5)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(5);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(6)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(6);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(7)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(7);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(8)
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(8);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(9)   
    	Load_Collective.Fz_Collective(n,5)=e_car.Engine.m_rpm(9);
    end
end



FZ_FL=zeros(8,1);  
FZ_FR=zeros(8,1);
FZ_RL=zeros(8,1);
FZ_RR=zeros(8,1);
FA_FL=zeros(8,1);
FA_FR=zeros(8,1);
FA_RL=zeros(8,1);
FA_RR=zeros(8,1);
FZ_time=zeros(8,1);
Count=zeros(8,1);
  
Load_Collective.Fa_Collective = [(e_car.Mass*lap.ay).*Weight_percentage Load_Collective.Fz_Collective(:,5) Load_Collective.Fz_Collective(:,6)]; 
Load_Collective.Fa_Collective(isnan(Load_Collective.Fa_Collective))=0;

for n=1:(length(Load_Collective.Fz_Collective(:,5))-1)    
	if Load_Collective.Fz_Collective(n,5)<= e_car.Engine.m_rpm(2)
        Count(1)=Count(1) + 1;
        FZ_FL(1)=FZ_FL(1) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(1)=FZ_FR(1) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(1)=FZ_RL(1) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(1)=FZ_RR(1) + Load_Collective.Fz_Collective(n,4);
        FA_FL(1)=FA_FL(1) + Load_Collective.Fa_Collective(n,1);
        FA_FR(1)=FA_FR(1) + Load_Collective.Fa_Collective(n,2);
        FA_RL(1)=FA_RL(1) + Load_Collective.Fa_Collective(n,3);
        FA_RR(1)=FA_RR(1) + Load_Collective.Fa_Collective(n,4);
        FZ_time(1)=FZ_time(1) + lap.time_seg(n,1);
	elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(3)
        Count(2)=Count(2) + 1;
        FZ_FL(2)=FZ_FL(2) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(2)=FZ_FR(2) + Load_Collective.Fz_Collective(n,1);
        FZ_RL(2)=FZ_RL(2) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(2)=FZ_RR(2) + Load_Collective.Fz_Collective(n,4);
        FA_FL(2)=FA_FL(2) + Load_Collective.Fa_Collective(n,1);
        FA_FR(2)=FA_FR(2) + Load_Collective.Fa_Collective(n,2);
        FA_RL(2)=FA_RL(2) + Load_Collective.Fa_Collective(n,3);
        FA_RR(2)=FA_RR(2) + Load_Collective.Fa_Collective(n,4);
        FZ_time(2)=FZ_time(2) + lap.time_seg(n,1);
	elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(4)
        Count(3)=Count(3) + 1;
        FZ_FL(3)=FZ_FL(3) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(3)=FZ_FR(3) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(3)=FZ_RL(3) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(3)=FZ_RR(3) + Load_Collective.Fz_Collective(n,4);
        FA_FL(3)=FA_FL(3) + Load_Collective.Fa_Collective(n,1);
        FA_FR(3)=FA_FR(3) + Load_Collective.Fa_Collective(n,2);
        FA_RL(3)=FA_RL(3) + Load_Collective.Fa_Collective(n,3);
        FA_RR(3)=FA_RR(3) + Load_Collective.Fa_Collective(n,4);
        FZ_time(3)=FZ_time(3) + lap.time_seg(n,1);
	elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(5)
        Count(4)=Count(4) + 1;
        FZ_FL(4)=FZ_FL(4) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(4)=FZ_FR(4) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(4)=FZ_RL(4) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(4)=FZ_RR(4) + Load_Collective.Fz_Collective(n,4);
        FA_FL(4)=FA_FL(4) + Load_Collective.Fa_Collective(n,1);
        FA_FR(4)=FA_FR(4) + Load_Collective.Fa_Collective(n,2);
        FA_RL(4)=FA_RL(4) + Load_Collective.Fa_Collective(n,3);
        FA_RR(4)=FA_RR(4) + Load_Collective.Fa_Collective(n,4);
        FZ_time(4)=FZ_time(4) + lap.time_seg(n,1);
	elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(6)
        Count(5)=Count(5) + 1;
        FZ_FL(5)=FZ_FL(5) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(5)=FZ_FR(5) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(5)=FZ_RL(5) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(5)=FZ_RR(5) + Load_Collective.Fz_Collective(n,4);
        FA_FL(5)=FA_FL(5) + Load_Collective.Fa_Collective(n,1);
        FA_FR(5)=FA_FR(5) + Load_Collective.Fa_Collective(n,2);
        FA_RL(5)=FA_RL(5) + Load_Collective.Fa_Collective(n,3);
        FA_RR(5)=FA_RR(5) + Load_Collective.Fa_Collective(n,4);
        FZ_time(5)=FZ_time(5) + lap.time_seg(n,1);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(7)
        Count(6)=Count(6) + 1;
        FZ_FL(6)=FZ_FL(6) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(6)=FZ_FR(6) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(6)=FZ_RL(6) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(6)=FZ_RR(6) + Load_Collective.Fz_Collective(n,4);
        FA_FL(6)=FA_FL(6) + Load_Collective.Fa_Collective(n,1);
        FA_FR(6)=FA_FR(6) + Load_Collective.Fa_Collective(n,2);
        FA_RL(6)=FA_RL(6) + Load_Collective.Fa_Collective(n,3);
        FA_RR(6)=FA_RR(6) + Load_Collective.Fa_Collective(n,4);
        FZ_time(6)=FZ_time(6) + lap.time_seg(n,1);
	elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(8)
        Count(7)=Count(7) + 1;
        FZ_FL(7)=FZ_FL(7) + Load_Collective.Fz_Collective(n,1); 
        FZ_FR(7)=FZ_FR(7) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(7)=FZ_RL(7) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(7)=FZ_RR(7) + Load_Collective.Fz_Collective(n,4);
        FA_FL(7)=FA_FL(7) + Load_Collective.Fa_Collective(n,1);
        FA_FR(7)=FA_FR(7) + Load_Collective.Fa_Collective(n,2);
        FA_RL(7)=FA_RL(7) + Load_Collective.Fa_Collective(n,3);
        FA_RR(7)=FA_RR(7) + Load_Collective.Fa_Collective(n,4);
        FZ_time(7)=FZ_time(7) + lap.time_seg(n,1);
    elseif Load_Collective.Fz_Collective(n,5)<=e_car.Engine.m_rpm(9)
        Count(8)=Count(8) + 1;
        FZ_FL(8)=FZ_FL(8) + Load_Collective.Fz_Collective(n,1);
        FZ_FR(8)=FZ_FR(8) + Load_Collective.Fz_Collective(n,2);
        FZ_RL(8)=FZ_RL(8) + Load_Collective.Fz_Collective(n,3);
        FZ_RR(8)=FZ_RR(8) + Load_Collective.Fz_Collective(n,4);
        FA_FL(8)=FA_FL(8) + Load_Collective.Fa_Collective(n,1);
        FA_FR(8)=FA_FR(8) + Load_Collective.Fa_Collective(n,2);
        FA_RL(8)=FA_RL(8) + Load_Collective.Fa_Collective(n,3);
        FA_RR(8)=FA_RR(8) + Load_Collective.Fa_Collective(n,4);
        FZ_time(8)=FZ_time(8) + lap.time_seg(n,1);
    end
        
            
end


Count(Count==0)=1;

FZ_FR=FZ_FR./Count;
FZ_FL=FZ_FL./Count;
FZ_RL=FZ_RL./Count;
FZ_RR=FZ_RR./Count;
FA_FR=FA_FR./Count;
FA_FL=FA_FL./Count;
FA_RL=FA_RL./Count;
FA_RR=FA_RR./Count;
FZ_time=FZ_time/lap.laptime;

FZ_n=e_car.Engine.m_rpm';
FZ_n(1,:)=[];

Load_Collective.FZ_n = [FZ_FL FZ_FR FZ_RL FZ_RR FZ_n FZ_time];
Load_Collective.FA_n = [FA_FL FA_FR FA_RL FA_RR FZ_n FZ_time];

%___________________Motormoment____________________________
Load_Collective.Torque_Collective = [lap.data.motor.lap.Current_per_Motor_FL lap.data.motor.lap.Current_per_Motor_FR lap.data.motor.lap.Current_per_Motor_RL lap.data.motor.lap.Current_per_Motor_RR lap.data.motor.rpm lap.time_seg];
Load_Collective.Torque_Collective(isnan(Load_Collective.Torque_Collective))=0;

for n=1:length(Load_Collective.Torque_Collective(:,5))
    if Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*1
        Load_Collective.Torque_Collective(n,5)=2500;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*2
        Load_Collective.Torque_Collective(n,5)=5000;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*3
        Load_Collective.Torque_Collective(n,5)=7500;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*4
        Load_Collective.Torque_Collective(n,5)=10000;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*5
        Load_Collective.Torque_Collective(n,5)=12500;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*6
        Load_Collective.Torque_Collective(n,5)=15000;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*7
        Load_Collective.Torque_Collective(n,5)=17500;
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm/8*8   
    	Load_Collective.Torque_Collective(n,5)=20000;
    end
end

M_FL=zeros(8,1);  
M_FR=zeros(8,1);
M_RL=zeros(8,1);
M_RR=zeros(8,1);
M_time=zeros(8,1);
Count=zeros(8,1);

for n=1:(length(Load_Collective.Torque_Collective(:,5))-1)    
	if Load_Collective.Torque_Collective(n,5)<= e_car.Engine.m_rpm(2)
        Count(1)=Count(1) + 1;
        M_FL(1)=M_FL(1) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(1)=M_FR(1) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(1)=M_RL(1) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(1)=M_RR(1) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(1)=M_time(1) + lap.time_seg(n,1);
	elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(3)
        Count(2)=Count(2) + 1;
        M_FL(2)=M_FL(2) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(2)=M_FR(2) + abs(Load_Collective.Torque_Collective(n,1));
        M_RL(2)=M_RL(2) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(2)=M_RR(2) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(2)=M_time(2) + lap.time_seg(n,1);
	elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(4)
        Count(3)=Count(3) + 1;
        M_FL(3)=M_FL(3) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(3)=M_FR(3) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(3)=M_RL(3) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(3)=M_RR(3) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(3)=M_time(3) + lap.time_seg(n,1);
	elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(5)
        Count(4)=Count(4) + 1;
        M_FL(4)=M_FL(4) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(4)=M_FR(4) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(4)=M_RL(4) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(4)=M_RR(4) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(4)=M_time(4) + lap.time_seg(n,1);
	elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(6)
        Count(5)=Count(5) + 1;
        M_FL(5)=M_FL(5) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(5)=M_FR(5) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(5)=M_RL(5) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(5)=M_RR(5) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(5)=M_time(5) + lap.time_seg(n,1);
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(7)
        Count(6)=Count(6) + 1;
        M_FL(6)=M_FL(6) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(6)=M_FR(6) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(6)=M_RL(6) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(6)=M_RR(6) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(6)=M_time(6) + lap.time_seg(n,1);
	elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(8)
        Count(7)=Count(7) + 1;
        M_FL(7)=M_FL(7) + abs(Load_Collective.Torque_Collective(n,1)); 
        M_FR(7)=M_FR(7) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(7)=M_RL(7) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(7)=M_RR(7) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(7)=M_time(7) + lap.time_seg(n,1);
    elseif Load_Collective.Torque_Collective(n,5)<=e_car.Engine.m_rpm(9)
        Count(8)=Count(8) + 1;
        M_FL(8)=M_FL(8) + abs(Load_Collective.Torque_Collective(n,1));
        M_FR(8)=M_FR(8) + abs(Load_Collective.Torque_Collective(n,2));
        M_RL(8)=M_RL(8) + abs(Load_Collective.Torque_Collective(n,3));
        M_RR(8)=M_RR(8) + abs(Load_Collective.Torque_Collective(n,4));
        M_time(8)=M_time(8) + lap.time_seg(n,1);
    end
end
    
Count(Count==0)=1;

M_FR=M_FR./Count;
M_FL=M_FL./Count;
M_RL=M_RL./Count;
M_RR=M_RR./Count;

M_time=M_time/lap.laptime;

M_n=e_car.Engine.m_rpm';
M_n(1,:)=[];

Load_Collective.M_n = [M_FL M_FR M_RL M_RR M_n M_time];

fig=figure('Name','Collective','Position',[10 10 850 650]);
Width={150,150,150,150,60,120};
uitable(fig,'Data', Load_Collective.FZ_n,'ColumnName',{'FZ Front Left [N]';'FZ Front Right [N]';'FZ Rear Left [N]';'FZ Rear Right [N]';'rpm';'time percentage'},'ColumnWidth',Width,'Position',[10 400 840 250])
uitable(fig,'Data', Load_Collective.FA_n,'ColumnName',{'FA Front Left [N]';'FA Front Right [N]';'FA Rear Left [N]';'FA Rear Right [N]';'rpm';'time percentage'},'ColumnWidth',Width,'Position',[10 210 840 250])
uitable(fig,'Data', Load_Collective.M_n,'ColumnName',{'Torque Front Left [Nm]';'Torque Front Right [Nm]';'Torque Rear Left [Nm]';'Torque Rear Right [Nm]';'rpm';'time percentage'},'ColumnWidth',Width,'Position',[10 10 840 250])

%{
fig2=figure('Name','Accelaration in x and y Direction','Position',[10 10 2000 800]);
hold on
plot(lap.time,lap.ax,LineWidth=1.5,Color='r');
plot(lap.time,lap.ay,LineWidth=1.5,Color='b');
xlim([0 lap.laptime]);
ylim([-25 30]);
grid minor
xlabel('Time [sec]');
ylabel('Acceleration [m/s^2]');
title('Acceleration in x and y Direction at ',track);
legend('Acceleration in x','Acceleration in y','Location','northeast');
hold off
%}
%saveas(fig,['Collective of FZ and T at ',track,'.jpg']);
%saveas(fig2,['Acceleration in x and y at ',track,'.jpg']);
end