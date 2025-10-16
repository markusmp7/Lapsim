classdef contestant
    % contestant class contains contestants for the class competition
    % 
    
    properties
        name
        car_parameter
        fuel_type
        
        
        total_points
        
        skidpad_points
        skidpad_time
        
        accel_points
        accel_time
        
        autox_points
        autox_time
        
        endurance_points
        endurance_time
        
        efficiency_points
        fuel_consumption
        energy_consumption
        eff_factor;
        
        
        data
    end
    
    methods
        function obj = contestant(name,car_parameter)
            obj.name = name;
            obj.car_parameter = car_parameter;
        end
    end
end

