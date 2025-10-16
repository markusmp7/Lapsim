% converts the steering wheel input to the steering angles on the wheels

function delta_deg = steering2wheel(obj,delta_in,vel)

% calculate front steering angles
switch obj.ackermann.mode
    case 1
        [fr,fl] = obj.getAckermann(delta_in);
    case 2
        fr = interp1(obj.ackermann.delta_in, obj.ackermann.FR, delta_in); 
        fl = interp1(obj.ackermann.delta_in, obj.ackermann.FL, delta_in);
    otherwise
        % to do replace with calculated Ackermann from percentage found in
        % 'obj.ackermann'
        fr = delta_in/obj.ackermann.steering_ratio;
        fl = delta_in/obj.ackermann.steering_ratio;
end

% calculate rear steering angles
% rws = 0... rws off, rws = 1... rws on
switch obj.rws
    case 0
        rl = zeros(numel(delta_in),1);
        rr = zeros(numel(delta_in),1);
    case 1
        rl = getRWS(obj,delta_in,vel*3.6);
        rr = getRWS(obj,delta_in,vel*3.6);
end



delta_deg = [fl,fr,rl,rr];
end