function obj = calculateEndurance(obj)
write_log('calculating endurance',1);
track = obj.endurance_track;
N_competitors = length(obj.competitors);
times = [];
%% ===== ENDURANCE (parallel) =====
% Voraussetzungen: obj (mit obj.sim, obj.endurance_n_laps), track, obj.competitors

% Pool starten
if isempty(gcp('nocreate'));  parpool;  end

% Anzahl Competitors
if ~exist('N_competitors','var') || isempty(N_competitors)
    N_competitors = numel(obj.competitors);
end

% times absichern
if ~exist('times','var') || isempty(times);  times = [];  end

% parfor-taugliche Inputs
car_params = cell(N_competitors,1);
for i = 1:N_competitors
    car_params{i} = obj.competitors(i).car_parameter;
end
simh = obj.sim;
trk  = track;
nLap = obj.endurance_n_laps;

% Logging
dq = parallel.pool.DataQueue;
afterEach(dq, @(msg) write_log(msg,2));

% Outputs
endurance_data = cell(N_competitors,1);
endurance_time = zeros(N_competitors,1);

% Parallel rechnen
parfor i = 1:N_competitors
    car = car_params{i};
    di  = simh.simulate(car, trk);
    endurance_data{i} = di;
    endurance_time(i) = di.laptime * nLap;
    send(dq, sprintf('%d of %d endurance calculated', i, N_competitors));
end

% Ergebnisse zurückschreiben
for i = 1:N_competitors
    obj.competitors(i).data.endurance = endurance_data{i};
    obj.competitors(i).endurance_time = endurance_time(i);
end
times = [times; endurance_time];




switch obj.rules
    case 'fsae'
        tmin = min(times);
        tmax = tmin*1.45;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).endurance_time;
            obj.competitors(i).endurance_points = 250*((tmax/tyour)-1)/((tmax/tmin)-1)+25;
            if tyour>tmax
                obj.competitors(i).endurance_points = 25;
            end
        end
    case 'fsg'
        tmin = min(times);
        tmax = tmin*1.333;
        Pmax = 325;

        endurance_points = [];
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).endurance_time;

            if tyour>=tmax
                obj.competitors(i).endurance_points = 0.1*Pmax;
            else 
                obj.competitors(i).endurance_points = 0.9*Pmax*(((tmax/tyour)-1)/0.333)+0.1*Pmax;
            end

            endurance_points = [endurance_points; obj.competitors(i).endurance_points];

        end
end