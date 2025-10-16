function rotor_loss = calculate_stator_loss(obj,parameters,rpm)
%CALCULATE_STATOR_LOSS Summary of this function goes here
%   Detailed explanation goes here
losses = parameters.Engine.iron_losses.Stator_iron_losses;
x_losses = losses(:,1);
y_losses = losses(:,2);
xp = rpm;
yp = interp1(x_losses,y_losses,xp,'linear','extrap');
rotor_loss = yp;
end

