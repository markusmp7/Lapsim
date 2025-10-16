function obj = calculateSkidPad(obj)
write_log('calculating skidpad',1);
times = [];
%% ===== SKIDPAD (parallel) =====
% Voraussetzungen: obj (mit obj.sim), obj.competitors vorhanden

% Pool starten
if isempty(gcp('nocreate'));  parpool;  end

% Anzahl Competitors
if ~exist('N_competitors','var') || isempty(N_competitors)
    N_competitors = numel(obj.competitors);
end

% times absichern
if ~exist('times','var') || isempty(times);  times = [];  end

% parfor-taugliche Inputs vorbereiten
car_params = cell(N_competitors,1);
for i = 1:N_competitors
    car_params{i} = obj.competitors(i).car_parameter;
end
simh = obj.sim;

% Logging
dq = parallel.pool.DataQueue;
afterEach(dq, @(msg) write_log(msg,2));

% Outputs
skidpad_data = cell(N_competitors,1);
skidpad_time = zeros(N_competitors,1);

% Parallel rechnen
parfor i = 1:N_competitors
    car = car_params{i};
    car.PowerTrain.max_velocity = inf;
    car.Aero.PG = 700;
    di  = simh.simulate(car, 'skidpad');
    skidpad_data{i} = di;
    skidpad_time(i) = di.laptime;
    send(dq, sprintf('%d of %d skidpad calculated', i, N_competitors));
end

% Ergebnisse zurückschreiben
for i = 1:N_competitors
    obj.competitors(i).data.skidpad = skidpad_data{i};
    obj.competitors(i).skidpad_time = skidpad_time(i);
end
times = [times; skidpad_time];




switch obj.rules
    case 'fsae'
        tmin = min(times);
        tmax = tmin*1.25;
        Pmax = 75;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).skidpad_time;
            obj.competitors(i).skidpad_points = 0.95*Pmax*((tmax/tyour)^2-1)/(0.5625)+0.05*Pmax;
            if tyour>tmax
                obj.competitors(i).skidpad_points = 3.5;
            end
        end
    case 'fsg'
        tmin = min(times);
        tmax = tmin*1.25;
        Pmax = 75;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).skidpad_time;

            if tyour>=tmax
                obj.competitors(i).skidpad_points = 0.05*Pmax;
            else 
                obj.competitors(i).skidpad_points = 0.95*Pmax*((tmax/tyour)^2-1)/(0.5625)+0.05*Pmax;
            end
            
        end
end