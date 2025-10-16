clear
%load old tire data, to have possible missing parameters
load('LC0_width_pressure_temp');
filename    = 'LC0_083_7'; %found in Z:\SAISON2016\DAQ\01_matlab_simulink\TMsimple\TM_Simple_Coefficients_Hoosier_Lc0_083_7

fz_nom              = 660;
fz_2nom             = 1320; %???
rs_nom              = 0;
reff                = 0;

fxmx_fzn            = 1700;
fxin_fzn            = 1400;
dfx0_fzn            = 40000;

fxmx_2fzn           = 2800;
fxin_2fzn           = 2500;
dfx0_2fzn           = 60000;

fymx_fzn            = 1650;
fyin_fzn            = 1600;
dfy0_fzn            = 500;

fymx_2fzn           = 2950;
fyin_2fzn           = 2900;
dfy0_2fzn           = 600;

rr                  = 0;

nL0_FzNom           = 0.3;    ...Dynamic tyre offset for small slip values at FzNom
nL0_2FzNom          = 0.38;     ...Dynamic tyre offset for small slip values at 2*FzNom

ts_FzNom            = 12.5;     ...SA where sign changes at FzNom
ts_2FzNom           = 15;       ...SA where sign changes at 2*FzNom

tinf_FzNom          = 19;       ...SA where sliding occurs at FzNom
tinf_2FzNom         = 17.5;     ...SA where sliding occurs at 2*FzNom

c_v_FzNom           = 110000; 
c_v_2FzNom          = 130000;
r_0                 = 0.2237;

mu_x0               = 2.3;
mu_y0               = 2.3;

save([filename,'.mat']);