classdef competition < handle
    %UNTITLED Summary of this class goes here
    %   Detailed explanation goes here
    
    properties
        rules   % FSAE or FSG
        name
        endurance_track
        endurance_n_laps
        autox_track
        
        competitors
        
        points
        
        sim
        
        points_for_bar
    end
    
    methods
        function obj = competition(endurance_track,endurance_n_laps,autox_track,rules)
            obj.endurance_track = endurance_track;
            obj.endurance_n_laps = endurance_n_laps;
            obj.autox_track = autox_track;
            obj.rules = rules;
            
            obj.sim = lapsim();
            obj.competitors = [];
        end
        
        function obj = addCompetitor(obj,competitor)
            obj.competitors = [obj.competitors; competitor];
        end
    end
end

