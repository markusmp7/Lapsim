classdef fscar
    %FSENDURANCE Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        competiton
        number
        name
        time
        speed
        score
        placing
    end
    
    methods
        function obj = fscar(competition_, number_, name_, time_,speed_ ,score_,placing_)
            obj.competiton = competition_;
            obj.number = number_;
            obj.name = name_;
            obj.time = time_;
            obj.speed = speed_;
            obj.score = score_;
            obj.placing = placing_;
        end
        function obj = changeScore(obj,score_)
            obj.score = score_;
        end
    end
end
