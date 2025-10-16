function iron_loss = calculate_iron_loss(obj,parameters,rpm)
%CALCULATE_IRON_LOSS Summary of this function goes here
%   Detailed explanation goes here
% ,iron_loss_data
losses = parameters.Engine.iron_losses.Stator_iron_losses;
x_losses = losses(:,1);
y_losses = losses(:,2);
xp = rpm;
yp = interp1(x_losses,y_losses,xp,'linear','extrap');
iron_loss = yp;
end

