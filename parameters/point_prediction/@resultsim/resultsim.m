classdef resultsim
    %RESULTSIM Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        competition
        lapsim_tracks 
        lapsim_car
        sim
        sim_result
        results
    end
    
    methods
        function obj = resultsim(sim_, competition_,tracks_,car_)
            obj.competition = competition_;
            obj.lapsim_tracks = tracks_;
            obj.lapsim_car = parameterfile2struct(car_);
            obj.sim = sim_;
        end
        function mod = startsim(obj)
            if obj.lapsim_tracks.endurance ~= "none"
                disp("---- Start calculating endurance laptime! ----");
                endurance_lap =  obj.sim.simulate(obj.lapsim_car,obj.lapsim_tracks.endurance);
                multi = 22000 / endurance_lap.track.dist(end);
                obj.sim_result.endurance = endurance_lap.laptime * multi;
                disp("---- End ccalculating endurance laptime! ----");
            end
            if obj.lapsim_tracks.autocross ~= "none"
                disp("---- Start calculating autocross laptime! ----");
                autocross_lap = obj.sim.simulate(obj.lapsim_car,obj.lapsim_tracks.autocross);
                obj.sim_result.autocross = autocross_lap.laptime;
                disp("---- End calculating autocross laptime! ----");
            end
            if obj.lapsim_tracks.efficency ~= "none"
                disp("---- Start calculating efficiency laptime! ----");
                efficiency_lap = obj.sim.simulate(obj.lapsim_car,obj.lapsim_tracks.efficency);
                obj.sim_result.efficency = efficiency_lap.laptime;
                disp("---- End calculating efficiency laptime! ----");
            end
            if obj.lapsim_tracks.acceleration ~= "none"
                disp("---- Start calculating acceleration laptime! ----");
                acceleration_lap =  obj.sim.simulate(obj.lapsim_car,obj.lapsim_tracks.acceleration);
                obj.sim_result.acceleration = acceleration_lap.laptime;
                disp("---- End calculating acceleration laptime! ----");
            end
            
            if obj.lapsim_tracks.skidpad ~= "none"
                disp("---- Start calculating skidpad laptime! ----");
                skidpad_lap = obj.sim.simulate(obj.lapsim_car,obj.lapsim_tracks.skidpad);
                obj.sim_result.skidpad = skidpad_lap.laptime;
                disp("---- End calculating skidpad laptime! ----");
            end 
            mod = obj;
        end
        function mod = calcpoints(obj)
            if obj.lapsim_tracks.skidpad ~= "none"
                obj.results.skidpad = fscompetition.calcskidpad(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,obj.sim_result.skidpad,true);
            else
                obj.results.skidpad = fscompetition.calcskidpad(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,0,false);
            end
            
            if obj.lapsim_tracks.endurance ~= "none"
                obj.results.endurance = fscompetition.calcendurance(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,obj.sim_result.endurance,true);
            else
                obj.results.endurance = fscompetition.calcendurance(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,0,false);
            end

            if obj.lapsim_tracks.autocross ~= "none"
                obj.results.autocross = fscompetition.calcautocross(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,obj.sim_result.autocross,true);
            else
                obj.results.autocross = fscompetition.calcautocross(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,0,false);
            end

            if obj.lapsim_tracks.efficency ~= "none"
                obj.results.efficency = fscompetition.calcefficency(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,true);
            else
                obj.results.efficency = fscompetition.calcefficency(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,false);
            end

            if obj.lapsim_tracks.acceleration ~= "none"
                obj.results.acceleration = fscompetition.calcacceleration(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,true);
            else
                obj.results.acceleration = fscompetition.calcacceleration(obj.competition.new_fscompetition,fscompetitionvenueenum.FSEAST,false);
            end

            obj.results.overall = fscompetition.calcoverall(obj.results.acceleration,obj.results.autocross,obj.results.efficency,obj.results.endurance,obj.results.skidpad);
            
            mod = obj;
        end
        function showresult(obj)
            s_sk = size(obj.results.skidpad);
            s_au = size(obj.results.autocross);
            s_en = size(obj.results.endurance);
            s_ef = size(obj.results.efficency);
            s_ac = size(obj.results.acceleration);
            s_ov = size(obj.results.overall);

            %% Print Skidpad
            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Time      | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end

            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Skidpad "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Skidpad ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Skidpad "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);

            for i = 1 : s_sk(1,2)
                if obj.results.skidpad(i).placing < 10
                    place = obj.results.skidpad(i).placing + " ";
                else
                    place = obj.results.skidpad(i).placing;
                end

                if obj.results.skidpad(i).number < 10
                    number = obj.results.skidpad(i).number + "  ";
                elseif obj.results.skidpad(i).number < 100
                    number = obj.results.skidpad(i).number + " ";
                else
                    number = obj.results.skidpad(i).number;
                end
                ns = strlength(obj.results.skidpad(i).name);
                name = obj.results.skidpad(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                ts = strlength(num2str(obj.results.skidpad(i).time));
                time = num2str(obj.results.skidpad(i).time);
                for t = ts : 8
                    time = time + " ";
                end
                score = obj.results.skidpad(i).score;
                disp(place + " | " + number +" | "+ name + " | " + time + " | " + score);
            end

            %% Print Endurance
            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Time      | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end

            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Endurance "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Endurance ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Endurance "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);

            for i = 1 : s_en(1,2)
                if obj.results.endurance(i).placing < 10
                    place = obj.results.endurance(i).placing + " ";
                else
                    place = obj.results.endurance(i).placing;
                end

                if obj.results.endurance(i).number < 10
                    number = obj.results.endurance(i).number + "  ";
                elseif obj.results.endurance(i).number < 100
                    number = obj.results.endurance(i).number + " ";
                else
                    number = obj.results.endurance(i).number;
                end
                ns = strlength(obj.results.endurance(i).name);
                name = obj.results.endurance(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                ts = strlength(num2str(obj.results.endurance(i).time));
                time = num2str(obj.results.endurance(i).time);
                for t = ts : 8
                    time = time + " ";
                end
                score = obj.results.endurance(i).score;
                disp(place + " | " + number +" | "+ name + " | " + time + " | " + score);
            end

            %% Print Autocross
            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Time      | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end

            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Autocross "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Autocross ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Autocross "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);

            for i = 1 : s_au(1,2)
                if obj.results.autocross(i).placing < 10
                    place = obj.results.autocross(i).placing + " ";
                else
                    place = obj.results.autocross(i).placing;
                end

                if obj.results.autocross(i).number < 10
                    number = obj.results.autocross(i).number + "  ";
                elseif obj.results.autocross(i).number < 100
                    number = obj.results.autocross(i).number + " ";
                else
                    number = obj.results.autocross(i).number;
                end
                ns = strlength(obj.results.autocross(i).name);
                name = obj.results.autocross(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                ts = strlength(num2str(obj.results.autocross(i).time));
                time = num2str(obj.results.autocross(i).time);
                for t = ts : 8
                    time = time + " ";
                end
                score = obj.results.autocross(i).score;
                disp(place + " | " + number +" | "+ name + " | " + time + " | " + score);
            end

            %% Print Efficiency
            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end

            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Efficency "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Efficency ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Efficency "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);

            for i = 1 : s_ef(1,2)
                if obj.results.efficency(i).placing < 10
                    place = obj.results.efficency(i).placing + " ";
                else
                    place = obj.results.efficency(i).placing;
                end

                if obj.results.efficency(i).number < 10
                    number = obj.results.efficency(i).number + "  ";
                elseif obj.results.efficency(i).number < 100
                    number = obj.results.efficency(i).number + " ";
                else
                    number = obj.results.efficency(i).number;
                end
                ns = strlength(obj.results.efficency(i).name);
                name = obj.results.efficency(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                score = obj.results.efficency(i).score;
                disp(place + " | " + number +" | "+ name + " | " + score);
            end

            %% Print Acceleration

            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Time      | Speed     | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end

            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Acceleration "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Acceleration ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Acceleration "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);
            
            for i = 1 : s_ac(1,2)
                if obj.results.acceleration(i).placing < 10
                    place = obj.results.acceleration(i).placing + " ";
                else
                    place = obj.results.acceleration(i).placing;
                end

                if obj.results.acceleration(i).number < 10
                    number = obj.results.acceleration(i).number + "  ";
                elseif obj.results.acceleration(i).number < 100
                    number = obj.results.acceleration(i).number + " ";
                else
                    number = obj.results.acceleration(i).number;
                end
                ns = strlength(obj.results.acceleration(i).name);
                name = obj.results.acceleration(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                ts = strlength(num2str(obj.results.acceleration(i).time));
                time = num2str(obj.results.acceleration(i).time);
                for t = ts : 8
                    time = time + " ";
                end
                ps = strlength(num2str(obj.results.acceleration(i).speed));
                speed = num2str(obj.results.acceleration(i).speed);
                for p = ps : 8
                    speed = speed + " ";
                end
                score = obj.results.acceleration(i).score;
                disp(place + " | " + number +" | "+ name + " | " + time + " | " + speed + " | " + score);
            end

            %% Overall
            hns = strlength("Name");
            headname = "Name";
            for hn = hns : 40
                headname = headname + " ";
            end
            ov_head = "P. | Nr. | " + headname + " | Score";

            ovhs = strlength(ov_head) + 3;
            ovhl = "";
            for ovh = 0 : ovhs
                ovhl = ovhl + "-";
            end
            
            ovbh = "";
            for ovbhi = 0 :  (ovhs - strlength(" Result Overall "))/2
                ovbh = ovbh + "-";
            end
            ovbh = ovbh +  " Result Overall ";
            for ovbhi = 0 :  (ovhs - strlength(" Result Overall "))/2
                ovbh = ovbh + "-";
            end

            disp(" ");
            disp(ovbh);
            disp(" ");
            disp(ov_head);
            disp(ovhl);

            for i = 1 : s_ov(1,2)
                if obj.results.overall(i).placing < 10
                    place = obj.results.overall(i).placing + " ";
                else
                    place = obj.results.overall(i).placing;
                end

                if obj.results.overall(i).number < 10
                    number = obj.results.overall(i).number + "  ";
                elseif obj.results.overall(i).number < 100
                    number = obj.results.overall(i).number + " ";
                else
                    number = obj.results.overall(i).number;
                end
                ns = strlength(obj.results.overall(i).name);
                name = obj.results.overall(i).name;
                for n = ns : 40
                    name = name + " ";
                end
                score = obj.results.overall(i).score;
                disp(place + " | " + number +" | "+ name + " | " + score);
            end
        end
    end
end

