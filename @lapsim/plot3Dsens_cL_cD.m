function [lap] = plot3Dsens_cL_cD(obj, parameters, track)
    % Zielgröße und Toleranzen
    tol = 0.1;             % Toleranz in kWh
    target_kWh = 6.5;
    v_lo = 60 / 3.6;       % min speed in m/s
    v_hi = 100 / 3.6;      % max speed in m/s

    % Parameterraum
    steps   = 2;
    lim_cD  = [1, 2];
    lim_cL  = [3, 6];

    % Initialisierung
    ind = 0;
    cL = [];
    cD = [];
    laptime = [];
    energy = [];
    lap = struct();

    par = parameters;

    for i = linspace(lim_cD(1), lim_cD(2), steps)
        for j = linspace(lim_cL(1), lim_cL(2), steps)
            ind = ind + 1;
            par.Aero.cD = i;
            par.Aero.cL = j;

            cD = [cD; i];
            cL = [cL; j];

            % Zielfunktion für Optimierung
            fun = @(v) energy_diff_from_target(v, obj, par, track, target_kWh);

            % fzero-Optionen
            opts = optimset('TolX', 1, ...
                            'MaxIter', 50, ...
                            'MaxFunEvals', 100, ...
                            'FunValCheck', 'on', ...
                            'Display', 'off');

            % Vorzeichenwechsel prüfen
            f_lo = fun(v_lo);
            f_hi = fun(v_hi);
            if f_lo * f_hi > 0
                warning('Kein Vorzeichenwechsel in [%g, %g] für cD=%.2f, cL=%.2f', ...
                         v_lo, v_hi, i, j);
                continue;
            end

            % eigene Bisection-Implementierung
            [v_opt, fval, success] = bisection_solver(fun, v_lo, v_hi, tol, 50);
            
            if ~success
                warning('Bisection hat nicht sauber konvergiert.');
            end


            % 🟢 Simulation mit optimierter Geschwindigkeit durchführen
%             par.PowerTrain.max_velocity = v_opt;
%             lap(ind) = obj.simulate(par, track);

            % Werte extrahieren
            laptime(end+1,1) = lap(ind).laptime;
            en = lap(ind).energy_consumption_data.energy_consumed_kwh;
            energy(end+1,1) = en;

            % Ausgabe
            fprintf('cD = %.3f, cL = %.3f, v_opt = %.2f km/h, E = %.3f kWh, ΔE = %.3e\n', ...
                    i, j, v_opt * 3.6, en, fval);

            write_log(sprintf('finished %d of %d laps in %s', ...
                ind, steps * steps, obj.track.name));
        end
    end

    % Ergebnisse ins Base-Workspace schreiben (optional)
    assignin('base', 'lap', lap);
    assignin('base', 'laptime', laptime);
    assignin('base', 'energy', energy);
    assignin('base', 'cL', cL);
    assignin('base', 'cD', cD);

    % Plot 1: Laptime über cL/cD
    figure();
    [xi, yi] = meshgrid(lim_cL(1):0.01:lim_cL(2), ...
                        lim_cD(1):0.01:lim_cD(2));
    F1 = scatteredInterpolant(cL, cD, laptime);
    zi1 = F1(xi, yi);
    contourf(xi, yi, zi1, 'ShowText', 'on');
    xlabel('cL'); ylabel('cD');
    title(['Laptime - ', obj.track.name]);
    saveFig([track, '_aero_cd_cl_laptime']);

    % Plot 2: Energie über cL/cD
    figure();
    F2 = scatteredInterpolant(cL, cD, energy);
    zi2 = F2(xi, yi);
    contourf(xi, yi, zi2, 'ShowText', 'on');
    xlabel('cL'); ylabel('cD');
    title(['Energy - ', obj.track.name]);
    saveFig([track, '_aero_cd_cl_energy']);

    if nargout == 0
        lap = [];
    end
end

% ---------------------------------------------------
% Lokale Zielfunktion ohne Cache – reine Energiedifferenz
function val = energy_diff_from_target(v, obj, par, track, target_kWh)
    par.PowerTrain.max_velocity = v;
    lap = obj.simulate(par, track);
    E = lap.energy_consumption_data.energy_consumed_kwh;
    val = abs(E) - abs(target_kWh);
end

function [v_mid, f_mid, success] = bisection_solver(fun, a, b, tol, max_iter)
    % Bisection-Methode zur Nullstellensuche
    % fun: Zielfunktion
    % a, b: Intervallgrenzen (müssen Vorzeichenwechsel enthalten)
    % tol: Toleranz auf fun(v)
    % max_iter: max. Iterationen

    fa = fun(a);
    fb = fun(b);

    if fa * fb > 0
        error('Bisection: Kein Vorzeichenwechsel im Intervall [%.3f, %.3f]', a, b);
    end

    for k = 1:max_iter
        v_mid = (a + b)/2;
        f_mid = fun(v_mid);

        fprintf('[%2d] v = %.2f km/h, f(v) = %.4f\n', ...
                 k, v_mid * 3.6, f_mid);

        if abs(f_mid) < tol || (b - a)/2 < 1e-6
            success = true;
            return;
        end

        if f_mid > 0
            b = v_mid;
            fb = f_mid;
        else
            a = v_mid;
            fa = f_mid;
        end
    end

    % Falls max_iter erreicht, letzte Werte zurückgeben
    v_mid = (a + b)/2;
    f_mid = fun(v_mid);
    success = false;
end
