function v_limit = optimize_vel(obj, parameters, track, target_kWh)

    % Funktion gibt speedlimit zurück bei gegeben Auto und Energieverbrauch
    % Solver arbeitet nach einer Bisectionsmethode + linear Interpolation
    % zwischen den Werten für mehr Efficients 

    tol = 0.0025; %Optimierer endet ebi target+-0,0025kWh, funktioniert recht gut
    % bei eine Toleranz von 0,005kWh werden meist unter 4 Iteration benötigt

    % Rückgabe: max Geschwindigkeit für gewünschten Energieverbrauch [m/s]
    v_lo = 40/3.6; %genauere Startwerte erhöhen kaum die Effizients
    v_hi = 130/3.6;
    max_iter = 15;

    fun = @(v) energy_diff(v, obj, parameters, track, target_kWh);

    f_lo = fun(v_lo);
    f_hi = fun(v_hi);

    if f_lo * f_hi > 0
        error('Kein Vorzeichenwechsel im Intervall [%.2f, %.2f] m/s. f(v_lo)=%.3f, f(v_hi)=%.3f', ...
              v_lo, v_hi, f_lo, f_hi);
    end

    use_midpoint = true;
    success = false;

    for k = 1:max_iter
        if use_midpoint
            v_mid = (v_lo + v_hi)/2;
            use_midpoint = false;
        else
            % Regula Falsi
            v_mid = v_lo - f_lo * (v_hi - v_lo) / (f_hi - f_lo);
        end

        f_mid = fun(v_mid);

        fprintf('[%2d] v = %.4f km/h, ΔE = %.5f\n', ...
                 k, v_mid * 3.6, f_mid);

        if abs(f_mid) < tol || abs(v_hi - v_lo) < 1e-6
            success = true;
            break;
        end

        if f_lo * f_mid < 0
            v_hi = v_mid;
            f_hi = f_mid;
        else
            v_lo = v_mid;
            f_lo = f_mid;
        end
    end

    if ~success
        warning('get_vel: Max. Iterationen erreicht oder keine Konvergenz.');
    end

    v_limit = v_mid;
end

function val = energy_diff(v, obj, par, track, target_kWh)
    par.PowerTrain.max_velocity = v;
    lap = obj.simulate(par, track);
    E = lap.energy_consumption_data.energy_total_needed_kwh;
    val = abs(E) - abs(target_kWh);
end

