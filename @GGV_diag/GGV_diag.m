classdef GGV_diag
    %GGV_DIAG is a 2D lookup table for a car's performance envelope
    %   It will be used in a laptime simulation, where velocity v and
    %   lateral acceleration ay will be known and longitudinal acceleration
    %   for acceleration and deceleration will be needed to be looked up.
    %
    %   Also a scattered interpolant will be used for a maximum lateral
    %   acceleration 1D lookup table to determine a ay/v curve to assign a
    %   veloctiy and lateral acceleration to a corner's apex.
    
    %   17/06/18 Markus Ager
    %   could be improved, by adding more data to each point (e.g. nmot,
    %   Forces, slip angles etc.)
    properties
        % must be column vectors!
        ax % ax nodes
        ay % ay nodes, must be positive!
        v  % velocity nodes
        % Scattered Interpolants
        Int
        ax0
        axzero
    end
    
    methods
        function obj = GGV_diag(ax,ay,v)
            if nargin <3
                error('not enough input parameters!');
            end
            % create a Scattered Interpolant "lookup table"
            obj = obj.create_scattered_interpolants(ax, ay, v);
        end
        
        function obj = create_scattered_interpolants(obj, ax, ay, vx)
            %% for whole ggv interpolation
            [ax_unique, ay_unique, vx_unique] = remove_duplicates(obj, ax, ay, vx);
            obj.Int = scatteredInterpolant(ay_unique, vx_unique, ax_unique);
            
            obj.ax = ax;
            obj.ay = ay;
            obj.v = vx;
        end
    end
end