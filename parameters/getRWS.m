%% getRWS
% function returns the rear wheel steering angle depending on the velocity
% and the front steering angle

function delta_rear = getRWS(delta_front,vel)
    delta_front = delta_front/2.9333;
    k = zeros(numel(vel),1);
    k(vel>=0 & vel<35) = -0.11;
    k(vel>=35 & vel<45) = 0.011*vel(vel>=35 & vel<45)-0.495;
    k(vel>=45 & vel<50) = 0;
    k(vel>=50 & vel<140) = 0.000857*vel(vel>=50 & vel<140)-0.042857;
    delta_rear = k.*delta_front;
end