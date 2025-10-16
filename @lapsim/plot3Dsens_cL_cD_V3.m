function [lap] = plot3Dsens_cL_cD_V3(obj, parameters, track)

    % Zielgröße
    target_kWh = 6.5;

    % Parameterraum
    steps   = 5;
    lim_cDA  = [1.3, 2.2]; %Untere Limit soll DRS sein
    lim_cLA  = [4.5, 7.5];

    % Initialisierung
    ind = 0;
    cLA = [];
    cDA = [];
    laptime = [];
    energy = [];
    lap = cell(steps^2, 1);

    par = parameters;

    for i = linspace(lim_cDA(1), lim_cDA(2), steps)
        for j = linspace(lim_cLA(1), lim_cLA(2), steps)
            ind = ind + 1;

            par.Aero.FArea = 1;

            par.Aero.cD = i;
            par.Aero.cL = j;

%             %% DRS Werte mit CdA und ClA interpolieren
%             CdA_vals     = [1.38, 1.83]; %[2020, 2025]
%             ClA_vals     = [4.70, 6.27]; %[2020, 2025]
%             CdA_drs_vals = [0.95, 1.12]; %[2020, 2025]
%             ClA_drs_vals = [2.87, 4.84]; %[2020, 2025]
% 
%             
%             % Lineare Interpolation
%             par.Aero.FArea_drson = 1;
%             par.Aero.cD_drson = interp1(CdA_vals, CdA_drs_vals, i, 'linear', 'extrap');
%             par.Aero.cL_drson = interp1(ClA_vals, ClA_drs_vals, j, 'linear', 'extrap');
%             %% 

            cDA = [cDA; i];
            cLA = [cLA; j];
            
            %Bestimmen der max Geschwindigkeit für gewünschten Energieverbrauch 
            v_opt = optimize_vel(obj, par, track, target_kWh);
            
            % Simulation mit errechneter Geschwindigkeit durchführen
            par.PowerTrain.max_velocity = v_opt;
            lap{ind} = obj.simulate(par, track);

            laptime = [laptime; lap{ind}.laptime];
            en = lap{ind}.energy_consumption_data.energy_total_needed_kwh;
            energy = [energy; en];

            % Ausgabe
            fprintf('cDA = %.3f, cLA = %.3f, v_opt = %.4f km/h, E = %.3f kWh, ΔE = %.3e\n', ...
                    i, j, v_opt * 3.6, en);

            write_log(sprintf('finished %d of %d laps in %s', ...
                ind, steps * steps, obj.track.name));
        end
    end

    % Ergebnisse ins Base-Workspace schreiben (optional)
    assignin('base', 'lap', lap);
    assignin('base', 'laptime', laptime);
    assignin('base', 'energy', energy);
    assignin('base', 'cLA', cLA);
    assignin('base', 'cDA', cDA);

    % Create lookup table for laptime
    [xi, yi] = meshgrid(linspace(lim_cLA(1), lim_cLA(2), 100), ...
    linspace(lim_cDA(1), lim_cDA(2), 100));
    F1 = scatteredInterpolant(cLA, cDA, laptime); %interpoliert die Rundenzeit
    zi1 = F1(xi, yi); %laptime

    % Create Ref Car
    ref_cLA = 6.16;
    ref_cDA = 1.86;
    aerogradient = 3.47;
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    aero2020  = [1.38, 4.7]; %CdA & CLA
    aero2021  = [1.49, 4.98];
    aero2022  = [1.59, 5.45];
    aero2023  = [1.47, 4.98];
    aero2025  = [1.83, 6.27];

    % Plot 1: Laptime über cLA/cDA
    figure();
    contourf(xi, yi, zi1, 'ShowText', 'on');
    xlabel('cLA'); ylabel('cDA');
    xlim([lim_cLA(1), lim_cLA(2)]);
    ylim([lim_cDA(1), lim_cDA(2)]);
    title(['Laptime - ', obj.track.name, ' | für ', num2str(target_kWh, '%.2f'), ' kWh Verbrauch', ' | DRS on']);
    hold on;

    % Markiere aktuelles Auto
    
    legend_text = strrep(par.filename, '_', '.');
    h = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(h, 'DisplayName', 'TANKIA 2024'); % Legendenname für den Punkt
    legend(h, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen

    % Markiere Auto 2020
    ref_cLA = aero2020(2);
    ref_cDA = aero2020(1);
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    a = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(a, 'DisplayName', 'TANKIA 2020'); % Legendenname für den Punkt
%     legend(a, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen

    % Markiere Auto 2021
    ref_cLA = aero2021(2);
    ref_cDA = aero2021(1);
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    b = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'b', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(b, 'DisplayName', 'TANKIA 2021'); % Legendenname für den Punkt
%     legend(b, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen

    % Markiere Auto 2022
    ref_cLA = aero2022(2);
    ref_cDA = aero2022(1);
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    c = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'c', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(c, 'DisplayName', 'TANKIA 2022'); % Legendenname für den Punkt
%     legend(c, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen

    % Markiere Auto 2023
    ref_cLA = aero2023(2);
    ref_cDA = aero2023(1);
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    e = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'm', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(e, 'DisplayName', 'TANKIA 2023'); % Legendenname für den Punkt
%     legend(e, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen
    hold on;

    % Markiere Auto 2025
    ref_cLA = aero2025(2);
    ref_cDA = aero2025(1);
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);
    n = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'y', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(n, 'DisplayName', 'TANKIA 2025'); % Legendenname für den Punkt
%     legend(n, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen


    
    % Erstelle die Aerogradientengerade
    lower_cda = min(cDA);  % minimaler cDA-Wert im Datensatz
    lower_cla = ref_cLA - abs(ref_cDA - lower_cda) * aerogradient;
    [~, ind_nearest] = min((cDA - lower_cda).^2 + (cLA - lower_cla).^2);
    lower_laptime = laptime(ind_nearest);
    
    upper_cda = max(cDA);  
    upper_cla = ref_cLA + abs(ref_cDA - upper_cda) * aerogradient;
    [~, ind_nearest_upper] = min((cDA - upper_cda).^2 + (cLA - upper_cla).^2);
    upper_laptime = laptime(ind_nearest_upper);
    
%     % Zeichnen Sie eine gerade Linie zwischen den beiden Punkten
    f = plot3([lower_cla, upper_cla],[lower_cda, upper_cda], ...
              [lower_laptime, upper_laptime],'k--', 'LineWidth', 2);
    set(f, 'DisplayName', ['Aerogradient = ', num2str(aerogradient, '%.2f')]);

    saveFig([track, '_aero_cdA_clA_laptime_DRS_on_3x3']);


    
    if nargout == 0
        lap = [];
    end
end

