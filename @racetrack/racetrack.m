
classdef racetrack
    %RACETRACK will hold all necessary geometric info for a laptime sim.
    %   first version will use x,y,(z) information in meters to create a
    %   tracks centerline and use a fixed track width to add left and right
    %   to define track limits. Further version will differ in this part!
    %   Also no information about banked corners will be used at this time.
    %
    %   Once the data is stored in this class the curvature k in each point
    %   is evaluated and stored for further use in the laptime simulation.
    
    % 17/06/22 Markus Ager
    % 18/04/16 Michael Kofler, added Dist and alpha
    
    properties
        rawx
        rawy
        rawz
        k
        u,v
        vlim
        x,y,z
        dir,dirN
        r
        local_v_min
        dist
        gradebeta %[rad], road grade
        name        %name of track
        alpha
    end
    
    methods
        function obj = racetrack(rawx,rawy,rawz)
            % create u
            if nargin < 2
                error('not enough input arguments');
            elseif nargin < 3
                obj.u = sqrt(gradient(rawx).^2+gradient(rawy).^2);
                rawz = zeros(size(rawx));
            else
                obj.u = sqrt(gradient(rawx).^2+gradient(rawy).^2+gradient(rawz).^2);
            end           
            
            obj.u(isnan(obj.u)) = 0;
            
            % create v
            obj.v = zeros(size(obj.u));
            
            % store raw data
            obj.rawx = rawx;
            obj.rawy = rawy;
            obj.rawz = rawz;
            

            % initialize r
            obj = update_r(obj,rawx,rawy,rawz);
            % update xyz
            obj = update_xyz(obj);
            % update k
            obj = update_k(obj);
            % update dist
            obj = updatedist(obj);
        end
        
        function obj = update_r(obj,rawx,rawy,rawz)                 
            % r is a matrix containing a list of colum vectors [x;y;z] for
            % each point on the driving line
            if nargin>1, obj.r = [rawx';rawy';rawz'];
            else, obj.r = [obj.x(:)';obj.y(:)';obj.z(:)']; end  
            obj.dir = gradient(obj.r);
            
            
            %normale auf r
            obj.dirN = zeros(size(obj.r));
            obj.dirN(1,:) = -obj.dir(2,:);
            obj.dirN(2,:) =  obj.dir(1,:); 
            
            for kk=1:length(obj.dirN)
                obj.dirN(:,kk) = obj.dirN(:,kk) /norm(obj.dirN(:,kk));
            end
            % z eq. zero if no banking
        end
        
        function obj = update_xyz(obj)            
            % kk x 3 matrix
            new_xyz = obj.r' + obj.dirN'.*[obj.v,obj.v,obj.v];
            
            obj.x = new_xyz(:,1);
            obj.y = new_xyz(:,2);
            obj.z = new_xyz(:,3);
            
            obj.u = sqrt(gradient(obj.x(:)).^2+gradient(obj.y(:)).^2+gradient(obj.z(:)).^2);
            obj.u(isnan(obj.u)) = 0;
        end
        
        function obj = update_k(obj)

            
            int1 = cross(gradient(obj.r),gradient(gradient(obj.r)));
            int2 = sqrt(sum(int1.^2,1));
            int3 = sqrt(sum(gradient(obj.r).^2,1)).^3;
            
            obj.k = int2./int3;          
        end
        
        function obj = update_v(obj,v)
            if (size(obj.v) ~= size(v))
                error('size of v does not match stored v''size');
            end
            obj.v = v;
            obj = update_xyz(obj);
            obj = update_r(obj);
            obj = update_xyz(obj);
        end
        
        function obj = update_gradebeta(obj)
            % obj = update_u(obj)
            
            s2D = sqrt(gradient(obj.x).^2 + gradient(obj.y).^2);
            s3D = obj.u;
            
            deltah = sqrt(s3D.^2 - s2D.^2).*sign(gradient(obj.z));
            
            obj.gradebeta = atan2(deltah,s2D);
        end
        
        function obj = updatedist(obj)
            
            obj.dist = cumtrapz(obj.u);
        
        end
        
        function obj = find_local_v_min(obj,maxV)
            invertedV = maxV*(-1)+max(maxV);
%             plot(invertedV);
            [~,locs] = findpeaks(invertedV);
            obj.local_v_min = locs;
        end
        function obj = getalpha(obj)
            obj.alpha = atan(diff(obj.y)./diff(obj.x));
            obj.alpha = [obj.alpha; obj.alpha(end)];
        end
            
    end
    
end

