clc; 
close all;
clear all;

% add required paths and set axis settings
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

e_car = parameterfile2struct('ev_4WD_PT19');
track = ['fsa'];
lap = sim.simulate(e_car, track);
%% Brake Moment
Torque_FL=lap.data.motor.lap.Torque_per_Motor_front.FL;
Torque_FR=lap.data.motor.lap.Torque_per_Motor_front.FR;
Torque_RL=lap.data.motor.lap.Torque_per_Motor_rear.RL;
Torque_RR=lap.data.motor.lap.Torque_per_Motor_rear.RR;

Torque=[Torque_FL/2 Torque_FR/2 Torque_RL/2 Torque_RR/2];
Torque(isnan(Torque))=0;
Torque(Torque>0)=0;
Torque=abs(Torque);
Recu_limit_momement=max(e_car.Engine.m_torque)*0.9;

Brake_moment_front=lap.energy_consumption_data.braking_force_data.front; %Heißt Brake_Force aber ist Bremsmoment
Brake_moment_rear=lap.energy_consumption_data.braking_force_data.rear;
Brake_moment_needed= [Brake_moment_front Brake_moment_front Brake_moment_rear Brake_moment_rear];
Brake_moment_needed=abs(Brake_moment_needed);

if e_car.PowerTrain.akku_recuperating==1
Brake_moment_needed(Brake_moment_needed<Recu_limit_momement*e_car.PowerTrain.GearRatio)=0;
end

Brake_moment=Brake_moment_needed-Torque*e_car.PowerTrain.GearRatio;
Brake_moment(Brake_moment<0)=0;

%%
time_seg=0;
q=1;
r=1;
b_mom=[0 0 0 0];

while q<=length(Brake_moment)-1
    if Brake_moment(q,1)==0
        while Brake_moment(q,1)==0
            if q==length(Brake_moment)
                time_seg=time_seg+lap.time_seg(q);
                time_now=lap.time(q);
                break
            end
            if Brake_moment(q+1,1)>0
                time_seg=time_seg+lap.time_seg(q);
                time_now=lap.time(q);
                q=q+1;
                break
            end
            time_seg=time_seg+lap.time_seg(q);
            q=q+1;
        end
    Brake_moment_sum(r,:)=b_mom;
    time_seg_sum(r,:)=time_seg;
    time_sum(r,:)=time_now;
    r=r+1;
    b_mom=[0 0 0 0];
    time_seg=0;
    end

    if Brake_moment(q,1)~=0
        count=1;
        while Brake_moment(q,1)~=0
            if q==length(Brake_moment)
                b_mom=b_mom+Brake_moment(q,:);
                time_seg=time_seg+lap.time_seg(q);
                time_now=lap.time(q);
                break
            end
            if Brake_moment(q+1,1)==0 
                b_mom=b_mom+Brake_moment(q,:);
                time_seg=time_seg+lap.time_seg(q);
                time_now=lap.time(q);
                q=q+1;
                break
            end
            b_mom=b_mom+Brake_moment(q,:);
            time_seg=time_seg+lap.time_seg(q);
            q=q+1;
            count=count+1;
        end
    Brake_moment_sum(r,:)=b_mom./count;
    time_seg_sum(r,:)=time_seg;
    time_sum(r,:)=time_now;
    r=r+1;
    b_mom=[0 0 0 0];
    time_seg=0;
    end
end




%%

Brake_moment_profil=["Time segment" "Time" "Brake Moment FL" "Brake_Moment_FR" "Brake Moment RL" "Brake_Moment_RR" ; 
    time_seg_sum time_sum Brake_moment_sum];

if e_car.PowerTrain.akku_recuperating == 0
    recu='_without_recup';
elseif e_car.PowerTrain.akku_recuperating ==1
    recu='_with_recup';
end

writematrix(Brake_moment_profil,['Brakemoment_profile_',track,recu,'.csv'])