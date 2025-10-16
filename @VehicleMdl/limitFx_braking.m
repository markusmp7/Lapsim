% calculates maximum possible braking force

function [FxF_max,FxR_max] = limitFx_braking(obj, FxT)
FxFL = FxT(:,1);
FxFR = FxT(:,2);
FxRL = FxT(:,3);
FxRR = FxT(:,4);

% compares between left and right
FxF_t = max(FxFL(FxFL<0),FxFR(FxFR<0));
FxR_t = max(FxRL(FxFL<0),FxRR(FxFR<0));

% compares with break balance
FxF_bb = obj.PowerTrain.brake_balance.*FxR_t./(1-obj.PowerTrain.brake_balance);
FxR_bb = FxF_t.*(1-obj.PowerTrain.brake_balance)/obj.PowerTrain.brake_balance;

FxF_max = max(FxF_t,FxF_bb);
FxR_max = max(FxR_t,FxR_bb);

% Fx = min(FxT,FxMx);
end