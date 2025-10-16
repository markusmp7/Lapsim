function [lap] = simSkidPad(obj,parameters)
lap = obj.simulate(parameters,'skidpad');
end