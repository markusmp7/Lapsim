classdef lap < handle
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        laptime
        calctime
        track
        ggV_drson
        ggV_drsoff
        vehicle
        vel
        time
        ax
        ay
        drs_ind
        laptime_drs_off
        s
        maxvel
        maxax
        maxay
        time_seg
        
        %explainatory variables
        apexes
        velFWD
        velBWD
        
        
        energy_consumption_data
        data
       
        
        GGV_BWD
        GGV_FWD
        raw4DYMD
        wholeGGV
        
        displayname
    end
    
    properties (Dependent)
        summary
    end
    methods
      function summary = get.summary(obj)
          energy_consumed = obj.energy_consumption_data.energy_consumed_SOC;
          time_recuperated = obj.energy_consumption_data.time_recuperating;
          I2 = obj.energy_consumption_data.I2_Wh_per_cell;
          S = obj.vehicle.Battery.S;
          P = obj.vehicle.Battery.P;
          maxvel = obj.maxvel*3.6;
          energy = obj.energy_consumption_data.nominal_energy;
          maxax = obj.maxax/9.81;
          maxay = obj.maxay/9.81;
          car_mass = obj.vehicle.Mass_car;
          %ohmic = obj.energy_consumption_data.P_ohmic;
          heat = obj.energy_consumption_data.battery_deltaT;
          continous_power = obj.energy_consumption_data.energy_consumed_kwh/obj.energy_consumption_data.total_time;
          
%             summary = table(obj.laptime, obj.maxvel, obj.maxax, energy_consumed,...
%                 energy_recuperated, energy_total, I2_per_cell, S, P, energy);
%             summary.Properties.VariableDescriptions = {'Lap Time', 'Max. Lateral Acc.',...
%                 'Max. Velocity', 'Max. Long. Acc.', 'Energy Consumed',...
%                 'Energy Recuperated', 'Total Energy', 'I^2_per_cell', 'cells in series', 'cells in parallel', 'energy in kWh'};
            summary = table(car_mass, S, P, energy, energy_consumed,time_recuperated, obj.laptime, maxvel, maxax, maxay,I2, heat, continous_power);
            summary.Properties.VariableDescriptions = {'car mass [kg]', 'cells in series','cells parallel',...
                'nominal Energy [kWh]','Energy Consumed [% SOC]','Time for Recuperation [sec]', 'laptime [sec]', 'max Velocity [km/h]', 'max ax [g]',...
                'max ay [g]','I^2 [kwh/ohm]','heat','continuous power [kW]'};          
            
            summary.Properties.RowNames = {obj.displayname};
      end
   end
end

