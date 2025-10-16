classdef VehicleMdl
    % Version 7
    % the class is initialized via a struct vehicleparameters containing the
    % vehicle parameters
    %
    % 31.01.2018        added plot YMD          koflerm
    % 18.02.2018        added vertical model    koflerm
    % 20.06.2018        changed structure a bit, one vehicle model for
    %                   YMD diagram and lapsim, koflerm
    % 21.06.2018        changed parameter names, camber and toe to structs
    % 25.06.2018        added Aero Map          koflerm
    % 30.01.2018        new structure v7        koflerm
    %
    % options.Fz_calc decides the Fz calculation accuracy, currently
    % available calculations methods are dynamicFz, dynamicFz_aeromap and
    % dynamicFz_springs
    %
    %
    %
    %
    
    properties
        Mass            % in kg
        InertiaZ        % in kgm^2 around Z axis at COG
        Wheelbase       % in m
        TrackF          % in m
        TrackR          % in m
        WeightDistr     % in - (front)
        
        Cog             % in m (struct cotaining x,y,z)
        
        RC_SM_z         % roll center in m
        RC_SMf_z        % roll center front in m
        RC_SMr_z        % roll center rear in m
        tire            % TMSimple
        tire_temp       % Tire Temperature (constant for whole lap)
        mu_track        % in -, tire friction at track (1) longitudinal (2) lateral
        
        rws             % rear wheel steering
        
        static_toe      % [fl, fr, rl, rr] in°
        static_camber   % [fl,fr,rl,rr] in°
        static_Fz       % static Fz [fl, fr, rl, rr] in N
        static_rh       % static ride height [fl, fr, rl, rr] in m
        ackermann       % 'pp' ... calculates from pickup points, value... calculates from value [-1...1] from -100% to 100%
        
        k_spring_f      % in N/m
        k_spring_r      % in N/m
        k_spring_f3     % in N/m
        k_arb_f         % in Nm/deg, roll stiffness front
        k_arb_r         % in Nm/deg, roll stiffness rear
        
        MR_spring_f     % in -
        MR_spring_r     % in -
        MR_arb_f        % in -
        MR_arb_r        % in -
        MR_spring_f3    % in -
        
        Aero            % Aero Struct containing Aero Distr, cL, cD, FArea, DRS
        
        Engine, PowerTrain % containing gearbox, engine map, efficiency
        
        ggV             % class containing ax in m/s^2, ay in m/s^2, v in m/s
        
        version         % model version
        options         % containing options regarding solver, Fz calc. etc., waitbars
        param_names     % parameter names
    end
    
    methods
        function obj = VehicleMdl(vehicleparameters)
            obj.version = 'v7';
            obj = obj.initialize_parameters(vehicleparameters);
            obj.options.waitbar = 0; %1... on, 0... off
            obj.options.parallel_computing = 0; %1... on 0... off
            obj.options.max_iterations = 400;
        end
        obj = initialize_parameters(obj,par)
    end
end

