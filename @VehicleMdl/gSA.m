%% gSA
% returns tire slip angle  in radiant

function SA = gSA(obj,vx,beta,psi_dot,delta)
%claude skript Sept.2017 page 685
a = obj.Wheelbase * (1-obj.WeightDistr);
b = obj.Wheelbase * obj.WeightDistr;
tf = obj.TrackF / 2;
tr = obj.TrackR / 2;

% 10 Einspurmodelle
betaT = atan2((vx.* tan(beta) + psi_dot * [a,a,-b,-b]),(vx + psi_dot * [-tf,tf,-tr,tr]));

% static toe, negativ toe = toe in
static_toe = ones(numel(vx),1)*obj.static_toe.*[1,-1,1,-1];
static_toe = deg2rad(static_toe);

SA = -betaT + delta + static_toe;
end