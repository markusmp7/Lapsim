function obj = calculateAutoX(obj)
write_log('calculating autocross',1);
track = obj.autox_track;
N_competitors = length(obj.competitors);
times = [];
%% ===== AUTOXCROSS (parallel) =====
% Voraussetzungen: obj (mit obj.sim), track, obj.competitors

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

% Logging
dq = parallel.pool.DataQueue;
afterEach(dq, @(msg) write_log(msg,2));

% Outputs
autox_data = cell(N_competitors,1);
autox_time = zeros(N_competitors,1);

% Parallel rechnen
parfor i = 1:N_competitors
    car = car_params{i};
    car.PowerTrain.max_velocity = inf;
    di  = simh.simulate(car, trk);
    autox_data{i} = di;
    autox_time(i) = di.laptime;
    send(dq, sprintf('%d of %d autocross calculated', i, N_competitors));
end

% Ergebnisse zurückschreiben
for i = 1:N_competitors
    obj.competitors(i).data.autox = autox_data{i};
    obj.competitors(i).autox_time = autox_time(i);
end
times = [times; autox_time];




switch obj.rules
    case 'fsae'
        tmin = min(times);
        tmax = tmin*1.45;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).autox_time;
            obj.competitors(i).autox_points = 118.5*((tmax/tyour)-1)/((tmax/tmin)-1)+6.5;
            if tyour>tmax
                obj.competitors(i).skidpad_points = 6.5;
            end
        end
    case 'fsg'
        tmin = min(times);
        tmax = tmin*1.25;
        Pmax = 100;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).autox_time;

            if tyour>=tmax
                obj.competitors(i).autox_points = 0.05*Pmax;
            else 
                obj.competitors(i).autox_points = 0.95*Pmax*(((tmax/tyour)-1)/0.25)+0.05*Pmax;
            end
            
        end
end