%% lapsim
% class that builds a framework to determine lap times of different tracks
% and vehicles
%
% example
% myLapSim = lapsim();
% myLap = myLapSim.simulate(myParameterStruct, myTrack);
%
% see help lapsim.simulate for further details

classdef lapsim < handle    
    properties
        parameters % struct containing parameter files
        track % @racetrack containing current track (todo: change name to selected_tracks)
        tracks % @racetrack containing all tracks
        model_version = '2.0'; % model_version number
        options % struct containing options such as solver limits etc.
    end
    
    methods
        function obj = lapsim(options)   
            % todo: implement input parser e.g. : lapsim('beta_lim', [-5, 5], 'delta_lim', [-80, 80]) 

            obj.options.waitbar = 0; 
            %obj.options.DRS = 0;

            
%             % stepsizes and limits for GGV accuracy

            obj.options.beta_lim    = [-5, 5];
            obj.options.delta_lim   = [-80, 80];
            obj.options.vx_lim      = [35/3.6, 135/3.6];
%             obj.options.vx_lim      = [35/3.6, 125/3.6];
%             obj.options.sr_lim      = [-0.3, 0.3];
            obj.options.sr_lim      = [-0.2, 0.2];

            if nargin<1
                obj.options.beta_steps  = 21;
                obj.options.delta_steps = 21;
                obj.options.vx_steps    = 41;
                obj.options.sr_steps    = 21;

            else
                obj.options.beta_steps  = options.step_size;
                obj.options.delta_steps = options.step_size;
                obj.options.vx_steps    = options.step_size*2;
                obj.options.sr_steps    = options.step_size;
            end
            % load all @racetrack tracks from folder into a struct
            % TODO: clear track folder up, give unique filenames names e.g.
            % fsa_endurance_2019, add track descriptions etc.
            obj.options.track_folder = 'Tracks\';
            obj.loadtracks(obj.options.track_folder);
            write_log('lapsim initialized using the following settings',2);
            disp(obj.options);
        end
    end
end

