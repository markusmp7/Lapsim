function [SR_an, SR_br, SA] = calculateTireSlipCenter(obj, parameters)
    
    % Vereinfacht im Schwerpunkt gerechnet nicht für jeden Reifen
    filename = parameters.tire_name;
    T = parameters.tire_temp;
    
    % Aufruf der Reifendaten für TMsimple
    tire = TMsimple(filename);

    %% Calc Fz
    % Aufruf der Aufstandskraft für TMsimple
    Fz_calc = calculateFz(obj, parameters);
    Fz = (Fz_calc.Fz_FL + Fz_calc.Fz_FR + Fz_calc.Fz_RL + Fz_calc.Fz_RR);%vereinfacht
    

    %% Calc Fy
    obj.ay(isinf(obj.ay)) = 25;
    obj.ay(isnan(obj.ay)) = 0;
    Fy = parameters.Mass.*obj.ay; %nur positive werte


    %% Calc Fx

    ind = obj.ax>=0;
    ax_fwd = obj.ax(ind); %forward
    ax_bwd = obj.ax(~ind); %backward accelerate = breaking

    
    % Vergabe von cL und cD Werte für DRS
    Aero_cL = zeros(length(obj.vel),1);
    Aero_cD = zeros(length(obj.vel),1);
    Aero_A = zeros(length(obj.vel),1);

    for i = 1:length(obj.drs_ind)
        if obj.drs_ind(i) == 0
            Aero_cL(i) = parameters.Aero.cL;
            Aero_cD(i) = parameters.Aero.cD;
            Aero_A(i) = parameters.Aero.FArea;     
        else 
            Aero_cL(i)= parameters.Aero.cL_drson;
            Aero_cD(i)= parameters.Aero.cD_drson;
            Aero_A(i)= parameters.Aero.FArea_drson;    
        end   
        i = i+1;
    end
    
    %Brechnung Zeit Bremsen und Beschleunigen
    
    FxAero = 0.5 *Aero_cD.*Aero_A.*1.2041 .*obj.vel.^2;
    Fz = (0.5*Aero_cL.*Aero_A.*1.2041.*obj.vel.^2 + parameters.Mass*9.81);
    
    % Rolling Force
    FxRoll = 0.015*Fz*4;
    
    F_fwd = zeros(length(obj.vel),1);
    F_bwd = zeros(length(obj.vel),1);
    Fx_fwd = zeros(length(obj.ax), 1);
    Fx_bwd = zeros(length(obj.ax), 1);
    
    F_fwd(ind) = ax_fwd*parameters.Mass*parameters.PowerTrain.lambda_drivetrain+FxAero(ind)+FxRoll(ind); %forward
    F_bwd(~ind) = ax_bwd*parameters.Mass*parameters.PowerTrain.lambda_drivetrain+FxAero(~ind)+FxRoll(~ind);

    %Resulting
    Fx_fwd(ind) = F_fwd(ind)./4;
    Fx_bwd(~ind) = F_bwd(~ind)./4;
    Fy = Fy./4;
    Fz = Fz./4;

    %% start tmsimple
   
    % Längs  
    fxmx = (tire.a1x * (Fz ./ tire.fz_nom) + tire.a2x * (Fz ./ tire.fz_nom) .^ 2) * (parameters.mu_track(1) / tire.mu_x0);
    dfx0 = tire.b1x * (Fz ./ tire.fz_nom) + tire.b2x * (Fz ./ tire.fz_nom) .^ 2;
    fxin = (tire.c1x * (Fz ./ tire.fz_nom) + tire.c2x * (Fz ./ tire.fz_nom) .^ 2) * (parameters.mu_track(1) / tire.mu_x0);
    
    % Quer
    fymx = (tire.a1y * (Fz ./ tire.fz_nom) + tire.a2y * (Fz ./ tire.fz_nom) .^ 2) * (parameters.mu_track(2) / tire.mu_y0);
    dfy0 = (tire.b1y * (Fz ./ tire.fz_nom) + tire.b2y * (Fz ./ tire.fz_nom) .^ 2) ;
    fyin = (tire.c1y * (Fz ./ tire.fz_nom) + tire.c2y * (Fz ./ tire.fz_nom) .^ 2) * (parameters.mu_track(2) / tire.mu_y0);
    
    Kx = fxmx;  
    Bx = pi-real(asin(fxin./fxmx)); 
    Ax = Kx.*Bx./dfx0;  
    
    Ky = fymx; 
    By = pi-real(asin(fyin./fymx));  
    Ay = Ky.*By./dfy0;  
    
    %Calc SR & SA (reverse TMSimple siehe Bachelorarbeit Florian Roiser)
    SR_an_raw = -Ax.*log(1-(asin((Fx_fwd)./Kx))./Bx);  
    SR_br_raw = abs(-Ax.*log(1-(asin((Fx_bwd)./Kx))./Bx)); %Bremsschlupf trotz Kraftumkehr als positiv definiert
    SA_raw = -Ay .* log(1 - (asin(Fy ./ Ky)) ./ By);


    %bei sehr kleinen Fx kann SR_an und SA ein komplexes Ergebnis (Fy>Ky) liefern,
    %hier hat der Wert kaum einen Einfluss (Fx<<) auf den Gesamtenergieverbrauch
    %und deshalb wird das Problem mit real() gelöst
    SR_an = real(SR_an_raw);  
    SR_br = real(SR_br_raw);
    SA = real(SA_raw);

%
end
