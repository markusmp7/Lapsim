function obj = calculateEfficiencyE(obj)
write_log('calculating efficiency',1);

energy_consumption_based_on_FSG_rules = [];  
endurance_time = [];


%% ===== EFFICIENCY / ENERGIEAUSWERTUNG (parallel) =====
% Voraussetzungen: obj.competitors(i).endurance_time sowie
% obj.competitors(i).data.endurance.energy_consumption_data.*
% (energy_consumed_kwh / energy_recuperated_kwh) sind bereits berechnet.

% Pool starten
if isempty(gcp('nocreate'));  parpool;  end

% Anzahl Competitors
N_competitors = numel(obj.competitors);

% Aggregationsvektoren absichern (wie in der Serienschleife)
if ~exist('energy_consumption_based_on_FSG_rules','var') || isempty(energy_consumption_based_on_FSG_rules)
    energy_consumption_based_on_FSG_rules = [];
end
if ~exist('endurance_time','var') || isempty(endurance_time)
    endurance_time = [];
end

% ---- parfor-taugliche Eingaben vorbereiten (nur lesen!) ----
endur_time_src = zeros(N_competitors,1);
energy_used_src = zeros(N_competitors,1);
energy_recup_src = zeros(N_competitors,1);
for i = 1:N_competitors
    endur_time_src(i) = obj.competitors(i).endurance_time;
    ecd = obj.competitors(i).data.endurance.energy_consumption_data;
    energy_used_src(i)  = ecd.energy_consumed_kwh;
    energy_recup_src(i) = ecd.energy_recuperated_kwh;
end

% ---- Logging über DataQueue (statt write_log im parfor) ----
dq = parallel.pool.DataQueue;
afterEach(dq, @(msg) write_log(msg, 2));

% ---- Outputs (parfor-kompatibel) ----
eff_time_out   = zeros(N_competitors,1);
energy_fsg_out = zeros(N_competitors,1);
energy_tot_out = zeros(N_competitors,1);

% ---- Parallel rechnen (keine direkten obj-Zugriffe!) ----
parfor i = 1:N_competitors
    eu = energy_used_src(i);
    er = energy_recup_src(i);

    eff_time_out(i)   = endur_time_src(i);
    energy_tot_out(i) = eu + er;         % für obj.competitors(i).energy_consumption
    energy_fsg_out(i) = eu + 0.9*er;     % FSG-Regeln

    send(dq, sprintf('%d of %d efficiency calculated', i, N_competitors));
end

% ---- Ergebnisse zurück ins Objekt auf dem Client schreiben ----
for i = 1:N_competitors
    obj.competitors(i).data.efficiency.time = eff_time_out(i);
    obj.competitors(i).energy_consumption   = energy_tot_out(i);
end

% ---- Aggregationsvektoren wie im Original anfügen ----
energy_consumption_based_on_FSG_rules = [energy_consumption_based_on_FSG_rules; energy_fsg_out];
endurance_time = [endurance_time; eff_time_out];



switch obj.rules
    case 'fsg'
        % min t and CO2 calculation
        tmin = min(endurance_time);
        
        % min eff factor calculation
        eff_factor = [];
        for i = 1:1:length(obj.competitors)
            obj.competitors(i).eff_factor = endurance_time(i).^2.*abs(energy_consumption_based_on_FSG_rules(i));
            eff_factor = [eff_factor; obj.competitors(i).eff_factor];
        end
        
        effmin = min(eff_factor);
        effmax = 1.5*effmin;
        
        % efficiency points calculation
        efficiency_points = [];
        for i = 1:1:length(obj.competitors)
            eff_your = obj.competitors(i).eff_factor;

            if eff_your>=effmax
                obj.competitors(i).efficiency_points = 0;
            else 
                obj.competitors(i).efficiency_points = 100*(effmax-eff_your)/(effmax-effmin);
            end
            
            efficiency_points = [efficiency_points; obj.competitors(i).efficiency_points];
        end
        
end
end
