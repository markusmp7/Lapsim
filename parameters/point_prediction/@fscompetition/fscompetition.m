classdef fscompetition
    %FSCOMPETITION Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        name
        overall
        acceleration
        skidpad
        autocross
        endurance
        efficiency
    end
    
    methods
        function obj = fscompetition(name_,overall_, acceleration_, skidpad_, autocross_, endurance_, efficiency_)
            obj.name = name_;
            obj.overall = overall_;
            obj.acceleration = acceleration_;
            obj.skidpad = skidpad_;
            obj.autocross = autocross_;
            obj.endurance = endurance_;
            obj.efficiency = efficiency_;
        end
    end
    methods(Static)
%% SortingMethod
         function [output] = fscarSort(input)
            tmp_out(1) = input(1);
            as = size(input);
            for i = 2 : as(1,2)
                element_in = input(i);
                j = i;
                while ((j > 1) && (tmp_out(j-1).score < element_in.score))
                    tmp_out(j) = tmp_out(j - 1);
                    j = j - 1;
                end
                tmp_out(j) = element_in;
            end
            for p = 1 : as(1,2)
                tmp_out(p).placing = p;
            end
            output = tmp_out;
         end
%% Overall
         function [result] = calcoverall(acc_,aut_,eff_,end_,skid_)
            %tmp_result = fscar.empty;
            tmp_as = size(acc_);
            as = tmp_as(1,2);
            for i = 1 : as
                tmp_result(i) = fscar(fscompetitionenum.OVERALL,acc_(i).number,acc_(i).name,0,0,acc_(i).score,0);
            end
        
            for c = 1 : as
                name = tmp_result(c).name;
                for c1 = 1 : as
                    if name == aut_(c1).name
                        tmp_result(c).score = tmp_result(c).score + aut_(c1).score;
                        break;
                    end
                end
                for c2 = 1 : as
                    if name == eff_(c2).name
                        tmp_result(c).score = tmp_result(c).score + eff_(c2).score;
                        break;
                    end
                end
                for c3 = 1 : as
                    if name == end_(c3).name
                        tmp_result(c).score = tmp_result(c).score + end_(c3).score;
                        break;
                    end
                end
                for c4 = 1 : as
                    if name == skid_(c4).name
                        tmp_result(c).score = tmp_result(c).score + skid_(c4).score;
                        break;
                    end
                end
            end
            result = fscompetition.fscarSort(tmp_result);
        end
 %% Efficency
         function [result] = calcefficency(obj,venue_,exist_)
            tmp_result = obj.efficiency;
            as = size(obj.efficiency);
            if exist_ == false
                tmp_car = tmp_result(1);
                for i  = 1 : as(1,2)
                    if tmp_result(i).name == "TUG Racing Team"
                        tmp_car = tmp_result(i);
                        break
                    end
                end
                if tmp_car.name ~= "TUG Racing Team"
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.EFFICIENCY,0,"Simulated Team",0,0,0,0);
                else   
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.EFFICIENCY,0,"Simulated Team",0,0,tmp_car.score,0);
                end
            else
                %get the fastest laptime of data
                t_max = obj.efficiency(1).time;
                for t = 1 : as(1,2)
                    if obj.efficiency(t).time < t_max && obj.efficiency(t).time > 0
                        t_max = obj.efficiency(t).time;
                    end
                end
                
                %check if calc laptime is the fastest
                first_one = false;
                if laptime_ <= t_max
                    first_one = true;
                    t_max = laptime_;
                end
            
                if first_one == true
                    %calc outcome if laptime is fastest
                    max_points = 0.0;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = 0.0;
                        max_points = 87.5;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = 0.0;
                        max_points = 100.0;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 0.0;
                        max_points = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = 0.0;
                        max_points = 0.0;
                    end
                    for i = 1 : as(1,2)
                        score = 0.0;
                        t_team = tmp_result(i).time;
                        if t_team ~= 0.0
                            if venue_ == fscompetitionvenueenum.FSEAST
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSITALY
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                                score = 0.0;
                            end
                            if score < 0
                                score = 0.0;
                            end
                        end
                        tmp_result(i).score = score;
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.EFFICIENCY,0,"Simulated Team",0,0,max_points,0);
                else
                    %calc outcome for laptime
                    t_team = laptime_;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = 0.0;
                    end
                    score = 0.0;
                    if laptime_ ~= 0.0
                        if venue_ == fscompetitionvenueenum.FSEAST
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSITALY
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                            score = 0.0;
                        end
                        if score < 0
                            score = 0.0;
                        end
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.EFFICIENCY,0,"Simulated Team",0,0,score,0);
                end
            end
            result = fscompetition.fscarSort(tmp_result);
         end
%% Acceleration
         function [result] = calcacceleration(obj, venue_, exist_)
            tmp_result = obj.acceleration;
            as = size(obj.acceleration);
            if exist_ == false
                tmp_car = tmp_result(1);
                for i  = 1 : as(1,2)
                    if tmp_result(i).name == "TUG Racing Team"
                        tmp_car = tmp_result(i);
                        break
                    end
                end
                if tmp_car.name ~= "TUG Racing Team"
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ACCELERATION,0,"Simulated Team",0,0,0,0);
                else   
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ACCELERATION,0,"Simulated Team",tmp_car.time,tmp_car.speed,tmp_car.score,0);
                end
            else
                %get the fastest laptime of data
                t_max = obj.acceleration(1).time;
                for t = 1 : as(1,2)
                    if obj.acceleration(t).time < t_max && obj.acceleration(t).time > 0
                        t_max = obj.acceleration(t).time;
                    end
                end
                
                %check if calc laptime is the fastest
                first_one = false;
                if laptime_ <= t_max
                    first_one = true;
                    t_max = laptime_;
                end
            
                if first_one == true
                    %calc outcome if laptime is fastest
                    max_points = 0.0;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = 0.0;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = 0.0;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 0.0;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = 0.0;
                        max_points = 75;
                    end
                    for i = 1 : as(1,2)
                        score = 0.0;
                        t_team = tmp_result(i).time;
                        if t_team ~= 0.0
                            if venue_ == fscompetitionvenueenum.FSEAST
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSITALY
                                score = 0.0;
                            elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                                score = 0.0;
                            end
                            if score < 0
                                score = 0.0;
                            end
                        end
                        tmp_result(i).score = score;
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ACCELERATION,0,"Simulated Team",laptime_,0,max_points,0);
                else
                    %calc outcome for laptime
                    t_team = laptime_;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 0.0;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = 0.0;
                    end
                    score = 0.0;
                    if laptime_ ~= 0.0
                        if venue_ == fscompetitionvenueenum.FSEAST
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSITALY
                            score = 0.0;
                        elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                            score = 0.0;
                        end
                        if score < 0
                            score = 0.0;
                        end
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ACCELERATION,0,"Simulated Team",laptime_,0,score,0);
                end
            end
            result = fscompetition.fscarSort(tmp_result);
         end
%% Autocross
         function [result] = calcautocross(obj,venue_,laptime_, exist_)
            tmp_result = obj.autocross;
            as = size(obj.autocross);

            if exist_ == false 
                tmp_car = tmp_result(1);
                for i  = 1 : as(1,2)
                    if tmp_result(i).name == "TUG Racing Team"
                        tmp_car = tmp_result(i);
                        break
                    end
                end
                if tmp_car.name ~= "TUG Racing Team"
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.AUTOCROSS,0,"Simulated Team",0,0,0,0);
                else   
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.AUTOCROSS,0,"Simulated Team",tmp_car.time,0,tmp_car.score,0);
                end
            else
                %get the fastest laptime of data
                t_max = obj.autocross(1).time;
                for t = 1 : as(1,2)
                    if obj.autocross(t).time < t_max && obj.autocross(t).time > 0
                        t_max = obj.autocross(t).time;
                    end
                end
                
                %check if calc laptime is the fastest
                first_one = false;
                if laptime_ <= t_max
                    first_one = true;
                    t_max = laptime_;
                end
            
                if first_one == true
                    %calc outcome if laptime is fastest
                    max_points = 0.0;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.25;
                        max_points = 100.0;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.25;
                        max_points = 100.0;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = t_max *1.25;
                        max_points = 100.0;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.25;
                        max_points = 100.0;
                    end
                    for i = 1 : as(1,2)
                        score = 0.0;
                        t_team = tmp_result(i).time;
                        if t_team ~= 0.0
                            if venue_ == fscompetitionvenueenum.FSEAST
                                score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                            elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                                score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                            elseif venue_ == fscompetitionvenueenum.FSITALY
                                score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                            elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                                score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                            end
                            if score < 0
                                score = 0.0;
                            end
                        end
                        tmp_result(i).score = score;
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.AUTOCROSS,0,"Simulated Team",laptime_,0,max_points,0);
                else
                    %calc outcome for laptime
                    t_team = laptime_;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.25;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.25;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = t_max *1.25;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.25;
                    end
                    score = 0.0;
                    if laptime_ ~= 0.0
                        if venue_ == fscompetitionvenueenum.FSEAST
                            score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                        elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                            score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                        elseif venue_ == fscompetitionvenueenum.FSITALY
                            score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                        elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                            score = 4.5 + (95.5 * (((t_max/t_team) - 1)/ 0.25));
                        end
                        if score < 0
                            score = 0.0;
                        end
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.AUTOCROSS,0,"Simulated Team",laptime_,0,score,0);
                end
            end
            result = fscompetition.fscarSort(tmp_result);
        end
 %% Endurance
         function [result] = calcendurance(obj,venue_,laptime_,exist_)
             tmp_result = obj.endurance;
            as = size(obj.endurance);

            if exist_ == false 
                tmp_car = tmp_result(1);
                for i  = 1 : as(1,2)
                    if tmp_result(i).name == "TUG Racing Team"
                        tmp_car = tmp_result(i);
                        break
                    end
                end
                if tmp_car.name ~= "TUG Racing Team"
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ENDURANCE,0,"Simulated Team",0,0,0,0);
                else 
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ENDURANCE,0,"Simulated Team",tmp_car.time,0,tmp_car.score,0);
                end
            else
                %get the fastest laptime of data
                t_max = obj.endurance(1).time;
                for t = 1 : as(1,2)
                    if obj.endurance(t).time < t_max && obj.endurance(t).time > 0
                        t_max = obj.endurance(t).time;
                    end
                end
                
                %check if calc laptime is the fastest
                first_one = false;
                if laptime_ <= t_max
                    first_one = true;
                    t_max = laptime_;
                end
            
                if first_one == true
                    %calc outcome if laptime is fastest
                    max_points = 0.0;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.333;
                        max_points = 325.0;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.333;
                        max_points = 325.0;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = t_max *1.333;
                        max_points = 325.0;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.333;
                        max_points = 325.0;
                    end
                    for i = 1 : as(1,2)
                        score = 0.0;
                        t_team = tmp_result(i).time;
                        if t_team ~= 0.0
                            if venue_ == fscompetitionvenueenum.FSEAST
                                score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                            elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                                score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                            elseif venue_ == fscompetitionvenueenum.FSITALY
                                score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                            elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                                score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                            end
                            if score < 0
                                score = 0.0;
                            end
                        end
                        tmp_result(i).score = score;
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ENDURANCE,0,"Simulated Team",laptime_,0,max_points,0); 
                else
                    %calc outcome for laptime
                    t_team = laptime_;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.333;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.333;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = t_max *1.333;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.333;
                    end
                    score = 0.0;
                    if laptime_ ~= 0.0
                        if venue_ == fscompetitionvenueenum.FSEAST
                            score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                        elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                            score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                        elseif venue_ == fscompetitionvenueenum.FSITALY
                            score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                        elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                            score = 25 + (300 * (((t_max/t_team) - 1)/ 0.333));
                        end
                        if score < 0
                            score = 0.0;
                        end
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.ENDURANCE,0,"Simulated Team",laptime_,0,score,0); 
                end
            end
            result = fscompetition.fscarSort(tmp_result);
         end
 %% Skidpad
        function [result] = calcskidpad(obj,venue_,laptime_, exist_)
            tmp_result = obj.skidpad;
            as = size(obj.skidpad);
            if exist_ == false 
                tmp_car = tmp_result(1);
                for i  = 1 : as(1,2)
                    if tmp_result(i).name == "TUG Racing Team"
                        tmp_car = tmp_result(i);
                        break
                    end
                end
                if tmp_car.name ~= "TUG Racing Team"
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.SKIDPAD,0,"Simulated Team",0,0,0,0);
                else
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.SKIDPAD,0,"Simulated Team",tmp_car.time,0,tmp_car.score,0);
                end
            else
                %get the fastest laptime of data
                t_max = obj.skidpad(1).time;
                for t = 1 : as(1,2)
                    if obj.skidpad(t).time < t_max && obj.skidpad(t).time > 0
                        t_max = obj.skidpad(t).time;
                    end
                end
                
                %check if calc laptime is the fastest
                first_one = false;
                if laptime_ <= t_max
                    first_one = true;
                    t_max = laptime_;
                end
            
                if first_one == true
                    %calc outcome if laptime is fastest
                    max_points = 0.0;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.25;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.25;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 1.5;
                        max_points = 75;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.25;
                        max_points = 75;
                    end
                    for i = 1 : as(1,2)
                        score = 0.0;
                        t_team = tmp_result(i).time;
                        if t_team ~= 0.0
                            if venue_ == fscompetitionvenueenum.FSEAST
                                score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                            elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                                score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                            elseif venue_ == fscompetitionvenueenum.FSITALY
                                score = 3.5 + (96.5 * (((t_max/t_team)^2 - 1)/ 1.25));
                            elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                                score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                            end
                            if score < 0
                                score = 0.0;
                            end
                        end
                        tmp_result(i).score = score;
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.SKIDPAD,0,"Simulated Team",laptime_,0,max_points,0);
                else
                    %calc outcome for laptime
                    t_team = laptime_;
                    if venue_ == fscompetitionvenueenum.FSEAST
                        t_max = t_max *1.25;
                    elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                        t_max = t_max *1.25;
                    elseif venue_ == fscompetitionvenueenum.FSITALY
                        t_max = 1.5;
                    elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                        t_max = t_max *1.25;
                    end
                    score = 0.0;
                    if laptime_ ~= 0.0
                        if venue_ == fscompetitionvenueenum.FSEAST
                            score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                        elseif venue_ == fscompetitionvenueenum.FSAUSTRIA
                            score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                        elseif venue_ == fscompetitionvenueenum.FSITALY
                            score = 3.5 + (96.5 * (((t_max/t_team)^2 - 1)/ 1.25));
                        elseif venue_ == fscompetitionvenueenum.FSALPEADRIA
                            score = 3.5 + (71.5 * (((t_max/t_team)^2 - 1)/ 0.5625));
                        end
                        if score < 0
                            score = 0.0;
                        end
                    end
                    tmp_result(as(1,2)+1) = fscar(fscompetitionenum.SKIDPAD,0,"Simulated Team",laptime_,0,score,0);
                end
            end
            result = fscompetition.fscarSort(tmp_result);
        end
    end
end

