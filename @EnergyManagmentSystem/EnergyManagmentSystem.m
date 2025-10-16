classdef EnergyManagmentSystem < handle
    %EMS Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        soc
        soc_start
        soc_end
        akkutemp
        akkutemp_start
        akkutemp_end
        lapsim
        vehicle 
        endurance_track
        distance
        
        data
             
    end
    
    methods
        function obj = EnergyManagmentSystem(lapsim,vehicle,endurance_track,soc,akkutemp)
            
            obj.endurance_track = endurance_track;
            obj.vehicle = vehicle; 
            obj.lapsim = lapsim;
            obj.soc = soc();
            obj.akkutemp = akkutemp();
            obj.soc_start = soc(1);
            obj.soc_end = soc(2);
            obj.akkutemp_start = akkutemp(1);
            obj.akkutemp_end = akkutemp(2);
            
            write_log(sprintf('A new Energymanagment System was created.'));
        end
        
        function obj = initialise_parameters(obj,distance)
            write_log(sprintf('Energymanagment System starting initializing'));
            %Track and distance information
            obj.distance = distance;
            obj.data.distance = distance; 
            obj.data.track = obj.endurance_track;
            obj.data.distance_per_lap = max(obj.lapsim.tracks.(obj.endurance_track).dist)/1000;
            %Calculating amount of laps
            amount_laps = round(distance / obj.data.distance_per_lap);
            obj.data.amount_laps = amount_laps;
            %Calculating Akku Kapa
            akku_kapa = obj.vehicle.Battery.kapa;
            akku_kapa_start = akku_kapa*(obj.soc_start/100);
            obj.vehicle.Battery.kappa = akku_kapa_start;
            obj.data.akku.kapa_start = akku_kapa_start;
            
            akku_kapa_end = akku_kapa*(obj.soc_end/100);
            obj.data.akku.kapa_end = akku_kapa_end;
            
            akku_kapa_usage = akku_kapa_start - akku_kapa_end;
            obj.data.akku.kapa_usage = akku_kapa_usage;
            
            akku_kapa_usage_perlap = akku_kapa_usage/obj.data.amount_laps;
            obj.data.akku.kapa_usage_perlap = akku_kapa_usage_perlap; 
            write_log(sprintf('Energymanagment System finished initializing'));
        end
        
         function obj = optimize_velocity(obj)
             
           b = true;
           i = 1;
           
           obj.vehicle.PowerTrain.max_velocity = Inf;

           lap = obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
           obj.data.simulation.reference.lap(i) = lap;
           calc_lap = lap;
           
           vlim = obj.data.simulation.reference.lap(i).maxvel;         

           while b == true
               
                obj.data.simulation.iterations.lap(i) = calc_lap;
                
                for u = 1: length(obj.data.simulation.iterations.lap(i).vel)
                    
                    if vlim < obj.data.simulation.iterations.lap(i).vel(u)
                        obj.data.simulation.iterations.lap(i).vel(u) = vlim;
                        obj.data.simulation.iterations.lap(i).ax(u) = 0;
                    end
                       
                end
           
                obj.EMS_calculate_energy(obj.data.simulation.iterations.lap(i));
                
           if abs(obj.data.simulation.iterations.lap(i).energy_consumption_data.energy_total_lap_kwh) <=  obj.data.akku.kapa_usage_perlap           
               obj.data.simulation.vmax = vlim*3.6; %Umwandlung in km/h
               obj.vehicle.PowerTrain.max_velocity = vlim; 
               obj.data.simulation.final = obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
               %obj.EMS_calculate_energy(obj.data.simulation.final);
               obj.vehicle.PowerTrain.max_velocity = 30/3.6;
               obj.data.simulation.snail_mode= obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
               obj.vehicle.PowerTrain.max_velocity = Inf; 
               obj.data.simulation.autox = obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
               obj.vehicle.PowerTrain.max_velocity = vlim; 
                write_log(sprintf('SoC Energy Optimization finished vlimit = %0.2f km/h.',obj.data.simulation.vmax));
                b = false; 

           else
               
               vlim = vlim -0.01;
               
           end   
           
           end
          
         end
         
          function obj = optimize_power(obj)
              
           write_log(sprintf('Starting power optimization for energy managment.'));
           b = true; 
           k = obj.vehicle.PowerTrain.akku_limit;
           obj.vehicle.PowerTrain.max_velocity = Inf;
           v = obj.vehicle.EMS;
           obj.vehicle.EMS = false; 
           u  = 1; 
           steps = [10000 5000 1000 500 250 100 50]
           for d = [1 2 3 4 5 6 7]
               while b == true

                   obj.vehicle.PowerTrain.akku_limit = k;
                   lap = obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
                   obj.data.power_limit.simulation.lap(u) = lap; 

                   if abs(obj.data.power_limit.simulation.lap(u).energy_consumption_data.energy_tot_consumed_kwh_per_lap) <=  obj.data.akku.kapa_usage_perlap          

                        write_log(sprintf('SoC Energy Optimization iteration stop Plimit = %0.2f W.',k));
                        k = k + steps(d);
                        b = false;

                   else 
                       k = k -steps(d); 
                       write_log(sprintf('Simulating with Plimit = %0.2f W.',k));
                   end
               end
               b = true; 
           end
           
           obj.vehicle.EMS = v; 
    end
 
 function obj = generate_table_soc(obj,n)
              
           write_log(sprintf('Starting generating look up table for energy managment.'));
           u = 1;
           v = 1;
           soc_list = linspace(obj.soc_start,obj.soc_end,n);
           distance_list = linspace(0,obj.data.distance,n);
           vlim_lookup_soc = ones(n,n);
           while u < n+1
               while v < n+1
                   
                    vlim_lookup_soc(v,u) = (obj.vehicle.Battery.kappa*((soc_list(v)-obj.soc_end)/100))/(obj.distance-distance_list(u));
                    
                    if vlim_lookup_soc(v,u) == Inf
                       vlim_lookup_soc(v,u) = vlim_lookup_soc(v,u-1);
                    end   
                    v = v+1;
               end
               v= 1;
               u = u +1;
           end
           obj.data.lookup_tables.n = n;
           obj.data.lookup_tables.energy_soc = vlim_lookup_soc;
           obj.data.lookup_tables.soc = soc_list;
           obj.data.lookup_tables.distance = distance_list;

    end
  function obj = generate_table_soc_vlim(obj)
              
           write_log(sprintf('Starting generating look up table for energy managment Strategy mode: Velocity limited.'));
           u = 1;
           v = 1;
           k = 1; 
           i = obj.data.lookup_tables.n;
           lookup_vlim = ones(i,i);
           v_autox = obj.data.simulation.autox.maxvel*3.6;
           energy_autox = abs(obj.data.simulation.autox.energy_consumption_data.energy_tot_consumed_kwh_per_lap);
           v_snail = 30;
           energy_snail = abs(obj.data.simulation.snail_mode.energy_consumption_data.energy_tot_consumed_kwh_per_lap);
           %obj.data.simulation.lookup.soc.vlim = ones(i,i);
           
           b = true;
           calc_lap = obj.data.simulation.autox;
           vlim = obj.data.simulation.autox.maxvel;
           
           while u < i+1
               while v < i+1
                                     
                    if obj.data.lookup_tables.energy_soc(v,u) > energy_autox
                        
                       obj.data.lookup_tables.energy_soc(v,u) = energy_autox;
                       lookup_vlim(v,u) = v_autox;
                    end
                       
                    if obj.data.lookup_tables.energy_soc(v,u) < energy_snail
                            
                        obj.data.lookup_tables.energy_soc(v,u)= energy_snail; 
                        lookup_vlim(v,u) = v_snail;                        
                    end 
                  v = v+1;
               end
              v= 1;
              u = u +1;
           end
    u = 1;
    v = 1;
           while u < i+1
               
            vlim = obj.data.simulation.autox.maxvel;   
            obj.vehicle.PowerTrain.max_velocity = vlim; 
            calc_lap = obj.lapsim.simulate(obj.vehicle,obj.endurance_track);
            energy = energy_autox;
            
               while v < i+1
                   
                    if lookup_vlim(v,u) == 1
                         
                       obj.data.simulation.lookup.soc.vlim(k) = calc_lap;
                       b = true; 
                       
                       while b == true
               
                            for s = 1: length(obj.data.simulation.lookup.soc.vlim(k).vel)

                                if vlim <obj.data.simulation.lookup.soc.vlim(k).vel(s)
                                    
                                    obj.data.simulation.lookup.soc.vlim(k).vel(s) = vlim;
                                    obj.data.simulation.lookup.soc.vlim(k).ax(s) = 0;
                                end             
                       
                            end
                            
                             obj.EMS_calculate_energy(calc_lap);
                             
                             energy = abs(calc_lap.energy_consumption_data.energy_tot_consumed_kwh_per_lap);
                             distanz = obj.data.distance_per_lap;
                             energy_km = energy*(1/distanz);
                             
                             energy_target = obj.data.lookup_tables.energy_soc(v,u);
                             
                               if isnan(energy_target)  
                                   break;
                               end

                               if abs(energy_km) <= energy_target  
                                   
                                   lookup_vlim(v,u) = vlim*3.6; 
                                   write_log(sprintf('SoC Energy Optimization vlimit = %0.2f km/h.',vlim*3.6));
                                   b = false; 
                                   k = k+1;
                               
                               else
                                   vlim = vlim -0.1;
                               end                    
                       end
                           
                    end                      
                    v = v+1;
                    
               end
              v= 1;
              u = u +1;
              
              if u == i+1
                  break;
              end
           end           
           
           obj.data.lookup_tables.energy_vlim = lookup_vlim;

    end  
  end
end
