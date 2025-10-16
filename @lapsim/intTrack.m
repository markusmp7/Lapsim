function [v,a] = intTrack(obj,track,ggv,maxV,dir,dim)
%INTTRACK integration along the track
%   Detailed explanation goes here

% initialize velocity vector as infinty
v       = inf(size(track.u));
v_tmp   = zeros(size(track.u));
a_y     = inf(size(track.u));
nmot    = inf(size(track.u));
% replace inf with local maximum cornering speeds
v(track.local_v_min) = maxV(track.local_v_min);
grad_u = track.u;

if strcmp(dim,'3d')
    ax_beta = sin(track.gradebeta)*9.81;
    ax_beta = zeros(size(track.u)); % delete this line
else
    ax_beta = zeros(size(track.u));
end

switch lower(dir)
    case {'f','fwd'} % forward integration
        s = track.local_v_min(1);
        % start from first 'apex' and integrate forward
        
        for kk = s:numel(v)-1 % start from last 'apex' and integrate forward
            a_y(kk) = v(kk)^2 * track.k(kk);
            a_x(kk) = abs(ggv.Int(a_y(kk),v(kk))) - ax_beta(kk); % LOOKUP SHOULD NOT RETURN NEGATIVE VALUES!

            v_tmp(kk+1) = v(kk) + grad_u(kk)/v(s)*a_x(kk); %could be right
            v_tmp(kk+1) = v(kk) + grad_u(kk)/v(kk)*a_x(kk); % could be wrong
                        
            if v_tmp(kk+1) <= min(v(kk+1),maxV(kk+1))
                v(kk+1) = v_tmp(kk+1);
            else
                v(kk+1) = maxV(kk+1);
            end
        end
        
        v(1) = v(end);
        for kk = 1:s
            a_y(kk) = v(kk)^2 * track.k(kk);
            a_x(kk) = abs(ggv.Int(a_y(kk),v(kk))) - ax_beta(kk); % LOOKUP SHOULD NOT RETURN NEGATIVE VALUES!

            v_tmp(kk+1) = v(kk) + grad_u(kk)/v(s)*a_x(kk); % could be right
            v_tmp(kk+1) = v(kk) + grad_u(kk)/v(kk)*a_x(kk); %could be wrong
                        
            if v_tmp(kk+1) <= min(v(kk+1),maxV(kk+1))
                v(kk+1) = v_tmp(kk+1);
            else
                v(kk+1) = maxV(kk+1);
            end
        end
        a_x(numel(v)) = 0;
            
    case {'b','bwd'} % backward integration
        s = track.local_v_min(end);     
        for kk = s:-1:2 % start from last 'apex' and integrate backwards
            a_y(kk) = v(kk)^2 * track.k(kk);
            a_x(kk) = abs(ggv.Int(a_y(kk),v(kk))) + ax_beta(kk); % SHOULD NOT RETURN NEGATIVE VALUES! Not sure about negative ax_beta here

            v_tmp(kk-1) = v(kk) + grad_u(kk)/v(s)*a_x(kk); % could be right
            v_tmp(kk-1) = v(kk) + grad_u(kk)/v(kk)*a_x(kk); %could be wrong
            
            if v_tmp(kk-1) <= min(v(kk-1),maxV(kk-1))
                v(kk-1) = v_tmp(kk-1);
            else
                v(kk-1) = maxV(kk-1);
            end
        end
        
        v(end) = v(1);
        for kk = numel(v):-1:s+1 % start from last 'apex' and integrate backwards
            a_y(kk) = v(kk)^2 * track.k(kk);
            a_x(kk) = abs(ggv.Int(a_y(kk),v(kk))) + ax_beta(kk); % SHOULD NOT RETURN NEGATIVE VALUES! Not sure about negative ax_beta here
            v_tmp(kk-1) = v(kk) + grad_u(kk)/v(s)*a_x(kk); % could be right
            v_tmp(kk-1) = v(kk) + grad_u(kk)/v(kk)*a_x(kk); %could be wrong
                        
            if v_tmp(kk-1) <= min(v(kk-1),maxV(kk-1))
                v(kk-1) = v_tmp(kk-1);
            else
                v(kk-1) = maxV(kk-1);
            end
        end
end

v(v>max(ggv.v)) = max(ggv.v);

a.ax = [a_x'];
a.ay = a_y;
