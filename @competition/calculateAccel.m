function obj = calculateAccel_2024(obj)
write_log('calculating accel',1);
times = [];
N_competitors = length(obj.competitors);
%% ===== ACCELERATION (parallel) =====
% Voraussetzungen: obj (mit obj.sim), obj.competitors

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

% Logging
dq = parallel.pool.DataQueue;
afterEach(dq, @(msg) write_log(msg,2));

% Outputs
accel_data = cell(N_competitors,1);
accel_time = zeros(N_competitors,1);

% Parallel rechnen
parfor i = 1:N_competitors
    car = car_params{i};
    car.PowerTrain.max_velocity = inf;
    di  = simh.simAccel(car);
    accel_data{i} = di;
    accel_time(i) = di.laptime;
    send(dq, sprintf('%d of %d accel calculated', i, N_competitors));
end

% Ergebnisse zurückschreiben
for i = 1:N_competitors
    obj.competitors(i).data.accel = accel_data{i};
    obj.competitors(i).accel_time = accel_time(i);
end
times = [times; accel_time];


switch obj.rules
    case 'fsae'
        tmin = min(times);
        tmax = tmin*1.25;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).accel_time;
            obj.competitors(i).accel_points = 95.5*((tmax/tyour)^2-1)/((tmax/tmin)^2-1)+4.5;
            if tyour>tmax
                obj.competitors(i).skidpad_points = 4.5;
            end
        end
    case 'fsg'
        tmin = min(times);
        tmax = tmin*1.5;
        Pmax = 75;
        
        for i = 1:1:length(obj.competitors)
            tyour = obj.competitors(i).accel_time;
            obj.competitors(i).accel_points = 0.95*Pmax*(((tmax/tyour)-1)/0.5)+0.05*Pmax;
        end
end