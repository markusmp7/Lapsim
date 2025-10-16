%% Akkupruefstand
clc; 
close all;
clear all;
 % add required paths and set axis settings
run('matlab_settings');
sim = lapsim();
% initialize lapsim object 
e_car = parameterfile2struct('ev_RWD_PT18');
e_car.EMS = true; 
lap = sim.simulate(e_car,'hockenheim_endurance');


%
lim_aeroeff = [1,4];
lim_cd = [0.8,2];
nsteps = 3;
laptime = [];
ind =0;
cars_comp = {};
aeroeff = {};
cars_no = 0;

track1 = 'hockenheim_endurance';
targets_soc = [100,10];
targets_akkutemp = [10,60];
distance = 22;

i = 0;
j = 0;
u = 1;
w = 0;

comp_cars_cL = [];
comp_cars_cD = [];

deltaj = (lim_cd(2)-lim_cd(1))/(nsteps-1); 

for i = linspace(lim_aeroeff(1),lim_aeroeff(2),nsteps)
    j = lim_cd(1);
    w = 1;
    while j<=lim_cd(2)
        ind = ind+1;
        cars_no = ind;
        cL = i*j;
        obj.Aero.cL = cL;
        obj.Aero.cD = j;
        aeroeff{u,w} = obj;
        
        Initialize EMS
        EMS1 = EnergyManagmentSystem(sim,obj,track1,targets_soc,targets_akkutemp);
        EMS1.initialise_parameters(distance);
        EMS1.optimize_soc(30); 
        obj.PowerTrain.max_velocity = EMS1.data.simulation.vmax;
        obj.fuel_type = 'e85';
        cars_comp{ind} = obj;
        car = contestant(sprintf('Car No.: %d',cars_no),cars_comp{ind});
        comp = comp.addCompetitor(car);
        comp_cars_cL(ind) = cL;
        comp_cars_cD(ind) = cD;
        write_log(sprintf('Car No.: %d was added to the competition',...
           cars_no)); 
       j = j + deltaj;  
       w = w+1;
    end 
    u = u+1;
end
write_log(sprintf('All cars where successfully added to the competition.'));


 write_log(sprintf('Starting simulation of competition.'));
 comp = comp.calculateEndurance();
 comp = comp.calculateAutoX();
 comp = comp.calculateSkidPad();
 comp = comp.calculateEfficiencyE();
 comp = comp.calculateAccel();
 write_log(sprintf('Finished competition simulation.'));

figure();
comp = comp.showPoints();
saveFig('concept_comparison_competition_FSG');

figure();
comp.showEnergyConsumed();


figure();
[xi,yi] = meshgrid(lim_cd(1):0.1:lim_cd(2),...
    lim_cd(1)*lim_aeroeff(1):0.1:lim_cd(2)*lim_aeroeff(2));
F = scatteredInterpolant(comp_cars_cD,comp_cars_cL,comp_points_cars,'natural','nearest');

zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Mass Car [kg]');
ylabel('Limited Velocity [km/h]');
title('Dynamic Points');

