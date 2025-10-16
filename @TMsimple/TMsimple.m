classdef TMsimple
    %UNTITLED4 Summary of this class goes here
    % version 3
    % 24.04.2018        Camber added         koflerm
    % 27.04.2018        Temperature added    koflerm
    
    properties 
        % Fz nominal
        fz_nom 
        
        % Fx,Fy parameters
        a1x
        a2x
        b1x
        b2x
        c1x
        c2x
        
        a1y
        a2y
        b1y
        b2y
        c1y
        c2y
        
        % MZ       
        nL0_FzNom 
        nL0_2FzNom  

        ts_FzNom   
        ts_2FzNom    

        tinf_FzNom  
        tinf_2FzNom
        
        %
        r_0
        c_v_FzNom
        c_v_2FzNom
        
        %
        Sg4     % Cambercoefficient at 4° Camber
        
        % temperature coefficients
        
        K1_t
        g_t
        B1_t
        A1_t
        
        k_t     % änderungsfaktor
        
        Ymax    % at Tmax
        
        Ymax_temp0
        
        T0
        Tnom
        
        % mu at tire test
        mu_x0
        mu_y0
    end
    
    methods
        function obj = TMsimple(filename)
            load(filename)
            
            obj.fz_nom      = fz_nom;

            obj.a1x = 2*fxmx_fzn - 0.5*fxmx_2fzn;
            obj.a2x =  -fxmx_fzn + 0.5*fxmx_2fzn;
            obj.b1x = 2*dfx0_fzn - 0.5*dfx0_2fzn;
            obj.b2x =  -dfx0_fzn + 0.5*dfx0_2fzn;
            obj.c1x = 2*fxin_fzn - 0.5*fxin_2fzn;
            obj.c2x =  -fxin_fzn + 0.5*fxin_2fzn;
               
            obj.a1y = 2*fymx_fzn - 0.5*fymx_2fzn;
            obj.a2y =  -fymx_fzn + 0.5*fymx_2fzn;
            obj.b1y = 2*dfy0_fzn - 0.5*dfy0_2fzn;
            obj.b2y =  -dfy0_fzn + 0.5*dfy0_2fzn;
            obj.c1y = 2*fyin_fzn - 0.5*fyin_2fzn;
            obj.c2y =  -fyin_fzn + 0.5*fyin_2fzn;
            
            
            %MZ
            obj.nL0_FzNom       = nL0_FzNom;    
            obj.nL0_2FzNom      = nL0_2FzNom;     

            obj.ts_FzNom        = ts_FzNom;    
            obj.ts_2FzNom       = ts_2FzNom;    

            obj.tinf_FzNom      = tinf_FzNom;  
            obj.tinf_2FzNom     = tinf_2FzNom;   
            
            %
            obj.r_0             = r_0;
            obj.c_v_FzNom       = c_v_FzNom;  
            obj.c_v_2FzNom      = c_v_2FzNom;
            
            obj.mu_x0           = mu_x0;
            obj.mu_y0           = mu_y0;
            
            % camber 
            obj.Sg4              = Sg4; % camber at 4° (usually 0.57~)
            
            % temperature
            obj.K1_t = K1_t;
            obj.g_t = g_t;
            obj.B1_t = B1_t;
            obj.A1_t = A1_t;
            obj.k_t = k_t;
            obj.Ymax = Ymax;
            obj.Ymax_temp0 = Ymax_temp0;
            obj.T0 = T0;
            obj.Tnom = 55;
            
        end
        
        function [FxT,FyT,Mz] = gForces(obj,Fz,SA,SR,IA,mu,T)
            
            fy_mx_t = obj.Ymax_temp0 + [obj.K1_t.*sin(obj.g_t.*obj.B1_t.*(1-exp((-abs(T-obj.T0))./obj.A1_t))).*sign(T-obj.T0)];
                        
            fxmx =(obj.a1x * Fz/obj.fz_nom + obj.a2x * (Fz/obj.fz_nom).^2)*(mu(1)/obj.mu_x0);
            dfx0 = obj.b1x * Fz/obj.fz_nom + obj.b2x * (Fz/obj.fz_nom).^2;
            fxin =(obj.c1x * Fz/obj.fz_nom + obj.c2x * (Fz/obj.fz_nom).^2)*(mu(1)/obj.mu_x0);
            fymx =(obj.a1y * Fz/obj.fz_nom + obj.a2y * (Fz/obj.fz_nom).^2)*(mu(2)/obj.mu_y0).*fy_mx_t/obj.Ymax;
            dfy0 = (obj.b1y * Fz/obj.fz_nom + obj.b2y * (Fz/obj.fz_nom).^2).*(obj.Tnom*obj.k_t./T+1-obj.k_t);
            fyin =(obj.c1y * Fz/obj.fz_nom + obj.c2y * (Fz/obj.fz_nom).^2)*(mu(2)/obj.mu_y0);
            
            
            Sg = -obj.Sg4/4*IA;
%             Sg = deg2rad(Sg);
            
            Kx = fxmx;
            Bx = pi-real(asin(fxin./fxmx));
            Ax = Kx .* Bx ./ dfx0;
            
            Ky = fymx;
            By = pi-real(asin(fyin./fymx));
            Ay = Ky .* By ./ dfy0;     
            
            % Weighing Factor
            G = Ay .* Kx .* Bx ./ Ax ./ Ky ./ By;

            slx     = SR;
            sly     = SA./(G+1e-5); % wieso 1e-5? 
            
            beta    = atan2(sly,slx);
            sc      = sqrt(slx.^2+sly.^2);
            
            % Pure Fx
            Fx = Kx .* sin(Bx.*(1-exp(-abs(sc)./Ax)).*sign(sc));        %maybe sc = SR
            
            % Pure Fy without camber
            Fy0 = Ky .* sin(By.*(1-exp(-abs(G.*sc)./Ay)).*sign(G.*sc));   % maybe G*sc = SA
            
            % Pure Fy with camber
            Fy = Ky .* sin(By.*(1-exp(-abs(G.*sc+Sg)./Ay)).*sign(G.*sc+Sg));
            
            % delta Fy pure
            dFy = Fy-Fy0;

            
            % Combined Force
            F  = 0.5 * (abs(Fx)+abs(Fy0)+(abs(Fx)-abs(Fy0)).*cos(2.*beta));
            
            FxT = F .* cos(beta);
            FyT = F .* sin(beta)+dFy;
            
            % MZ
            nL0 = (obj.nL0_2FzNom - obj.nL0_FzNom)/obj.fz_nom .* (Fz-obj.fz_nom) + obj.nL0_FzNom;
            ts = (obj.ts_2FzNom - obj.ts_FzNom)/obj.fz_nom .* (Fz-obj.fz_nom) + obj.ts_FzNom;
            tinf = (obj.tinf_2FzNom - obj.tinf_FzNom)/obj.fz_nom .* (Fz-obj.fz_nom) + obj.tinf_FzNom;
            
            c_v = (obj.c_v_2FzNom - obj.c_v_FzNom)/obj.fz_nom .* (Fz-obj.fz_nom) + obj.c_v_FzNom;
            
            rstat = obj.r_0 - Fz ./ c_v;
            L = 2*sqrt(obj.r_0.^2 - rstat.^2);
            
            temp2 = -nL0 .* (abs(SA)-ts)./ ts .*...
                ((tinf-abs(SA))./(tinf-ts)).^2;  
            
            nL = -0.5.*(sign(abs(SA)-ts)-1).* nL0 .* (1-abs(SA)./ts) + ...
                -0.5.*(sign(abs(SA)-tinf)-1).*...
                 0.5.*(sign(abs(SA)-ts)+1).*temp2;
             
            Mz = -Fy .* nL .*L;
        end
        
        function [SRmax] = gSRmx(obj,Fz,Torque,r_e)
            %r_e =f(Fz) ?
            fxmx =(obj.a1x * Fz/obj.fz_nom + obj.a2x * (Fz/obj.fz_nom).^2)*(mu(1)/obj.mu_x0);
            dfx0 = obj.b1x * Fz/obj.fz_nom + obj.b2x * (Fz/obj.fz_nom).^2;
            fxin =(obj.c1x * Fz/obj.fz_nom + obj.c2x * (Fz/obj.fz_nom).^2)*(mu(1)/obj.mu_x0);
            
            Kx = fxmx;
            Bx = pi-real(asin(fxin./fxmx));
            Ax = Kx .* Bx ./ dfx0;
                   
            % Pure Fx, Fy
%             Fx = Kx .* sin(Bx.*(1-exp(-abs(SR)./Ax)).*sign(SR));
            
            SRmax = -Ax.*log(1-asin(Torque./obj.r_0)./Bx);
        end
        
    end
    
end

