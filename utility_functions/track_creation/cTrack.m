function [ track ] = cTrack( spd , yaw_rate , frq , n1 , n2 , orientation , preview)
%cTrack creates a vector of [x,y,s] along a cars calculated trajectory
%   from the cars velocity and lateral acceleration a trajectory will be
%   calculated. Its output will be Mx3 Matrix with points in x, y and
%   distance from the start s
%   spd (velocity) in kmh
%   yaw_rate(lateral acceleration) in deg/s
%   frq (logging frequency) in Hz

%   orientation of the car

switch nargin
    case 3
        preview = 0;
        orientation = 0;        
        n2 = numel(spd);        
        n1 = 1;
    case 4
        preview = 0;
        orientation = 0;        
        n2 = numel(spd);
    case 5
        preview = 0;
        orientation = 0;
    case 6
        preview = 0;
end

v = spd/3.6;
y = -yaw_rate * pi()/180;
phi = cumsum(y(n1:n2)./frq);

track(:,1) = cumsum(v(n1:n2) .* sin(phi+orientation) ./ frq);
track(:,2) = cumsum(v(n1:n2) .* cos(phi+orientation) ./ frq);
track(:,3) = cumsum(v(n1:n2) ./ frq);

% switch preview
%     case 1
%         figure()
%         scatter(track(:,1),track(:,2),40,v(n1:n2)*3.6,'filled');
%         axis equal
%     otherwise
% end

end
