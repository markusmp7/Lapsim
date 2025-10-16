function obj = initialize_parameters(obj,par)
    obj.Mass            = par.Mass;
    obj.InertiaZ        = par.InertiaZ;    
    obj.Wheelbase       = par.Wheelbase; 
    obj.TrackF          = par.TrackF;    
    obj.TrackR          = par.TrackR;    
    obj.WeightDistr     = par.WeightDistr;
    obj.Cog.z           = par.Cog.z;
    obj.Cog.y           = par.Cog.y;
    obj.Cog.x           = par.Cog.x;
    obj.RC_SM_z         = par.RC_SM_z;
    obj.mu_track        = par.mu_track;
    
    obj.ackermann       = par.ackermann;
    
    obj.Aero            = par.Aero;
            
    obj.Engine          = par.Engine;
    obj.PowerTrain      = par.PowerTrain;
            
    obj.static_toe      = par.static_toe;
    obj.static_camber   = par.static_camber;
    
    obj.static_rh       = par.static_rh;
    
    obj.k_spring_f      = par.k_spring_f;
    obj.k_spring_r      = par.k_spring_r;
    
    obj.k_spring_f3     = par.k_spring_f3;

    obj.k_arb_f         = par.k_arb_f;
    obj.k_arb_r         = par.k_arb_r;
    
    obj.MR_spring_f 	= par.MR_spring_f;
    obj.MR_spring_r     = par.MR_spring_r;
    obj.MR_arb_f        = par.MR_arb_f;
    obj.MR_arb_r        = par.MR_arb_r;
    obj.MR_spring_f3    = par.MR_spring_f3;

    obj.tire            = TMsimple(par.tire_name);
    obj.tire_temp       = par.tire_temp;
    obj.rws             = par.rws;
    
    obj.static_Fz = 9.81 * [obj.Mass/2*obj.WeightDistr, ...
                obj.Mass/2*obj.WeightDistr, ...
                obj.Mass/2*(1-obj.WeightDistr), ...
                obj.Mass/2*(1-obj.WeightDistr)];
    obj.param_names     = par.parameters_name;
end