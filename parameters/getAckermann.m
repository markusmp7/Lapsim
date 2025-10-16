%output: steerangle inner wheel, steer angle outer wheel; input:
%steering-wheel angle (pos. anti clock )
%
% todo: input arguments chassis pickup points
% 02.03.2018 added parallel computing option


function [r,l] = getAckermann(delta)
r = [];
l = [];

% Punkte der vorderen Aufhängung
dt.rvwk= [ 0.0000; 590; 0.0000];             % W: wheel rim center
dt.rvak= [-210.179; 155.917; -97.125];       % A: lower control arm @ chassis rear
dt.rvbk= [ 17.954; 153.937; -99.985];        % B: lower control arm @ chassis front
dt.rvck= [ -10.32; 515.545; -77.904];        % C: lower control arm @ wheel body
dt.rvdk= [-182.754; 237.576; 22.323];        % D: upper control arm @ body rear
dt.rvek= [ 159.57; 230.166; 42.307];         % E: upper control arm @ body front
dt.rvfk= [-33.093; 490.575; 84.732];         % F: upper control arm @ wheel body [-1561.025; 480.505; 87.117]
dt.rvrk= [50; 153.659; -100.387];            % R: drag link @ rack
dt.rvqk= [35.028; 549.72; -76.406];          % Q: drag link @ wheel body
dt.r=13;                                     %radius gear(steering system


for i = 1:1:size(delta,1)
    
    u=dt.r*delta(i)*pi()/180;
    
    li = steerangle( u,dt );
    re = steerangle( -u,dt );
    
    r = [r;-re];
    l = [l; li];
end

end
