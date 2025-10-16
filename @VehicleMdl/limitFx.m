% version 2: added efficiency
% version 3: adapted to electric vehicle, i.e. all wheel driven
% version 4: adapted to akku 

function [Fx,data] = limitFx(obj, vx, SR, FxT, r_0)

% declare gearratios now, code readability
GearRatio = obj.PowerTrain.GearRatio;

motor_torque = obj.Engine.m_torque*obj.Engine.Power*obj.PowerTrain.efficiency./obj.Engine.Power_scaling;

WheelTorque = motor_torque * GearRatio;
WheelSpeedvx     = obj.Engine.m_rpm' ./ GearRatio /60 * 2 * pi * obj.tire.r_0; % in m/s


WheelTorqueInter  = interp1(WheelSpeedvx,WheelTorque,vx.*(1+SR),'linear').*obj.PowerTrain.DrivenWheels;

WheelTorqueInter(vx.*(1+SR)>max(WheelSpeedvx)) = 0;

nmot = vx.*(1+SR).*GearRatio*60/(2*pi*obj.tire.r_0);

nmot(vx.*(1+SR)>max(WheelSpeedvx)) = 0;


% begrenzung auf 80kW Akkuleistung
motor_torque = interp1(obj.Engine.m_rpm,obj.Engine.m_torque,nmot).*obj.PowerTrain.DrivenWheels;
p_motor = nmot*pi/30.*motor_torque;

% zur kontrolle, waren beide gleich, passt
% p_motor_am_rad = vx.*(1+SR)/obj.tire.r_0.*WheelTorqueInter;
motor_eff = interp2(obj.Engine.rpm, obj.Engine.torque,obj.Engine.efficiency,nmot, motor_torque);
motor_eff(isnan(motor_eff)) = 0;

eff_tot = motor_eff*obj.PowerTrain.efficiency*obj.PowerTrain.inverter_efficiency;

p_akku_mot = p_motor./eff_tot;
p_akku_mot(isnan(p_akku_mot)) = 0;

p_akku = sum(p_akku_mot,2);
over_80kw = p_akku>=obj.PowerTrain.akku_limit;

% split torque equally on all 4 tires
max_wheeltorque = obj.PowerTrain.akku_limit.*eff_tot(over_80kw,:)./sum(obj.PowerTrain.DrivenWheels)./nmot(over_80kw)./pi.*30.*GearRatio;
WheelTorqueInter(over_80kw,:) = max_wheeltorque.*obj.PowerTrain.DrivenWheels;

WheelTorqueInter(WheelTorqueInter<0) = 0;     % limit to positive only

p_motor_am_rad = nmot./GearRatio.*pi./30.*WheelTorqueInter;
p_akku_mot = p_motor_am_rad./eff_tot;
p_akku_mot(isnan(p_akku_mot)) = 0;

p_akku = sum(p_akku_mot,2);

if max(p_akku)>obj.PowerTrain.akku_limit+1
    warning('Achtung: Akku über 80kW')
end

data.p_akku = p_akku;
data.torque = WheelTorqueInter;

FxMx = WheelTorqueInter ./ r_0;
FxMx(FxMx<0) = 0;

Fx = min(FxT,FxMx);

end