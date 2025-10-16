function [lap] = plot3Dsens_cL_DRS_cD_DRS(obj, parameters, track)

    % Zielgröße und Toleranzen
%     tol = 0.005;             % Toleranz in kWh, 0.001 guter Wert
    tol = 0.0025;             % Toleranz in kWh, 0.001 guter Wert
    target_kWh = 6.5;

    % Parameterraum
    steps   = 5;
    lim_cDA_drs  = [0.8, 1.2]; %Untere Limit soll DRS sein
    lim_cLA_drs  = [2.7, 5];

    % Initialisierung
    ind = 0;
    cLA_drs = [];
    cDA_drs = [];
    laptime = [];
    energy = [];
    lap = cell(steps^2, 1);

    par = parameters;

    for i = linspace(lim_cDA_drs(1), lim_cDA_drs(2), steps)
        for j = linspace(lim_cLA_drs(1), lim_cLA_drs(2), steps)
            ind = ind + 1;

            par.Aero.FArea = 1;
            par.Aero.FArea_drson = 1;

            par.Aero.cD_drson = i;
            par.Aero.cL_drson = j;

            cDA_drs = [cDA_drs; i];
            cLA_drs = [cLA_drs; j];
            
            %Bestimmen der max Geschwindigkeit für gewünschten Energieverbrauch 
            v_opt = get_vel(obj, par, track, target_kWh, tol);
            
            % Simulation mit errechneter Geschwindigkeit durchführen
            par.PowerTrain.max_velocity = v_opt;
            lap{ind} = obj.simulate(par, track);

            laptime = [laptime; lap{ind}.laptime];
            en = lap{ind}.energy_consumption_data.energy_total_needed_kwh;
            energy = [energy; en];

            % Ausgabe
            fprintf('cDA_drs = %.3f, cLA_drs = %.3f, v_opt = %.4f km/h, E = %.3f kWh, ΔE = %.3e\n', ...
                    i, j, v_opt * 3.6, en);

            write_log(sprintf('finished %d of %d laps in %s', ...
                ind, steps * steps, obj.track.name));
        end
    end

    % Ergebnisse ins Base-Workspace schreiben (optional)
    assignin('base', 'lap', lap);
    assignin('base', 'laptime', laptime);
    assignin('base', 'energy', energy);
    assignin('base', 'cLA_drs', cLA_drs);
    assignin('base', 'cDA_drs', cDA_drs);

    % Create lookup table for laptime
    [xi, yi] = meshgrid(linspace(lim_cLA_drs(1), lim_cLA_drs(2), 100), ...
    linspace(lim_cDA_drs(1), lim_cDA_drs(2), 100));
    F1 = scatteredInterpolant(cLA_drs, cDA_drs, laptime); %interpoliert die Rundenzeit
    zi1 = F1(xi, yi); %laptime

    % Create Ref Car
    ref_cLA = 3.6;
    ref_cDA = 1.05;
    [ind_nearest1, ~] = dsearchn([xi(:) yi(:)], [ref_cLA ref_cDA]);
    ref_laptime = zi1(ind_nearest1);

    % Plot 1: Laptime über cLA/cDA
    figure();
    contourf(xi, yi, zi1, 'ShowText', 'on');
    xlabel('cLA drs'); ylabel('cDA drs');
    xlim([lim_cLA_drs(1), lim_cLA_drs(2)]);
    ylim([lim_cDA_drs(1), lim_cDA_drs(2)]);
    title(['Laptime - ', obj.track.name, ' | für ', num2str(target_kWh, '%.2f'), ' kWh Verbrauch']);
    hold on;

    % Markiere aktuelles Auto
    
    legend_text = strrep(par.filename, '_', '.');
    h = scatter3(ref_cLA, ref_cDA, ref_laptime, 100, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'Marker', 'o', 'LineWidth', 2);
    set(h, 'DisplayName', 'TANKIA 2024'); % Legendenname für den Punkt
    legend(h, 'Location', 'NorthWest');  % Legende im oberen rechten Eck anzeigen


    saveFig([track, '_aero_cdA_drs_clA_drs_laptime_5x5']);
    
    if nargout == 0
        lap = [];
    end
end

