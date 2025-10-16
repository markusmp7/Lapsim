function Motor_torque = calculate_motor_torque(obj,parameters)
ax = obj.ax;
vel = obj.vel;
drs = obj.drs_ind;
vehicle = parameters;

m = vehicle.Mass; %fahrzeugmasse
brake_balance = vehicle.PowerTrain.brake_balance;
DrivenWheels = vehicle.PowerTrain.DrivenWheels;
tire_radius = vehicle.tire_radius;
recu_on = vehicle.PowerTrain.akku_recuperating;
recu_ratio = vehicle.PowerTrain.recu_ratio;
i_ges = vehicle.PowerTrain.GearRatio;
current_coef = vehicle.Engine.current_coefficient;
i = 1;
time_seg = obj.track.u./obj.vel;
% Vergabe von cL und cD Werte für DRS
Aero_cL= drs;
Aero_cD = drs;
Aero_A = drs;  


for i = 1:length(drs)
    if drs(i) == 0
        Aero_cL(i) = vehicle.Aero.cL;
        Aero_cD(i) = vehicle.Aero.cD;
        Aero_A(i) = vehicle.Aero.FArea;     
    else 
        Aero_cL(i)= vehicle.Aero.cL_drson;
        Aero_cD(i)= vehicle.Aero.cD_drson;
        Aero_A(i)= vehicle.Aero.FArea_drson;    
    end   
    i = i+1;
end
i = 1;
%Brechnung Fahrwiderstandskräfte
FxAero = 0.5 *Aero_cD.*Aero_A.*1.2041 .*vel.^2;
Fz = 0.5*Aero_cL.*Aero_A.*1.2041.*vel.^2 + m*9.81;
%Rolling Force
FxRoll = 0.015*Fz;
%Berechnung Drehmomentenverteilung
 Fz_FL = obj.data.tire.Fz.Fz_FL.*DrivenWheels(1);
 Fz_FR = obj.data.tire.Fz.Fz_RL.*DrivenWheels(2);
 Fz_RL = obj.data.tire.Fz.Fz_RL.*DrivenWheels(3);
 Fz_RR = obj.data.tire.Fz.Fz_RR.*DrivenWheels(4);
 Fz_sum = Fz_FL + Fz_FR+Fz_RL+Fz_RR;
 Torque_dist = zeros(length(vel),4);
 Torque_dist = [Fz_FL./Fz_sum,Fz_FR./Fz_sum,Fz_RL./Fz_sum,Fz_RR./Fz_sum];
%Definierung Matrizen Momente
Torque_Front_Left =zeros(length(vel),1);
Torque_Front_Right =zeros(length(vel),1);
Torque_Rear_Left = zeros(length(vel),1);
Torque_Rear_Right =zeros(length(vel),1);


    while i < length(ax)

        if ax(i) < 0
            Torque_Front_Left(i) = (((ax(i)*m+FxAero(i)+FxRoll(i))/(1+brake_balance))*tire_radius*(1/i_ges)*Torque_dist(i,1)).*recu_ratio*recu_on; 
            Torque_Front_Right(i) = (((ax(i)*m+FxAero(i)+FxRoll(i))/(1+brake_balance))*tire_radius*recu_ratio*recu_on*(1/i_ges)*Torque_dist(i,2)).*recu_ratio*recu_on; 
            Torque_Rear_Left(i) = (((ax(i)*m+FxAero(i)+FxRoll(i))*(brake_balance/(1+brake_balance)))*tire_radius*recu_ratio*recu_on*(1/i_ges)*Torque_dist(i,3)).*recu_ratio*recu_on; 
            Torque_Rear_Right(i) = (((ax(i)*m+FxAero(i)+FxRoll(i))*(brake_balance/(1+brake_balance)))*tire_radius*recu_ratio*recu_on*(1/i_ges)*Torque_dist(i,4)).*recu_ratio*recu_on; 
        else
             Torque_Front_Left(i) = (ax(i)*m+FxAero(i)+FxRoll(i))*tire_radius*(1/i_ges)*Torque_dist(i,1); 
             Torque_Front_Right(i) = (ax(i)*m+FxAero(i)+FxRoll(i))*tire_radius*(1/i_ges)*Torque_dist(i,2); 
             Torque_Rear_Left(i) = (ax(i)*m+FxAero(i)+FxRoll(i))*tire_radius*0.5*(1/i_ges)*Torque_dist(i,3); 
             Torque_Rear_Right(i) = (ax(i)*m+FxAero(i)+FxRoll(i))*tire_radius*0.5*(1/i_ges)*Torque_dist(i,4); 
        end

        i = i+1;   

    end
    
Torque_Front.FL = Torque_Front_Left;
Torque_Front.FR = Torque_Front_Right;
Torque_Rear.RL = Torque_Rear_Left;
Torque_Rear.RR = Torque_Rear_Right;
Motor_torque.rpm = ((vel*60*i_ges)/(2*pi*tire_radius));
Motor_torque.Torque_per_Motor_front = Torque_Front;
Motor_torque.Torque_per_Motor_rear = Torque_Rear; 
Motor_torque.Current_per_Motor_FL = Torque_Front_Left.*current_coef;
Motor_torque.Current_per_Motor_FR = Torque_Front_Right.*current_coef;
Motor_torque.Current_per_Motor_RL = Torque_Rear_Left.*current_coef;
Motor_torque.Current_per_Motor_RR = Torque_Rear_Right.*current_coef;

end




