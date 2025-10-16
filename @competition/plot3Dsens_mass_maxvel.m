function [comp,maxvel_comp_cars,mass_comp_cars] = plot3Dsens_mass_maxvel(obj,competition,steps )
%PLOT3DSENS_MASS_MAXVEL Summary of this function goes here
%   Detailed explanation goes here
comp = competition;
lim_vmax = [45/3.6,120/3.6];
lim_mass = [150,200];
nsteps = steps;
laptime = [];
ind =0;
cars_comp = {};
cars_no = 0;
energy = [];
mass_driver = 80;%kg

%par = parameters;
i = 0;
j = 0;
deltaj = (lim_mass(2)-lim_mass(1))/(nsteps-1); 
for i = linspace(lim_vmax(1),lim_vmax(2),nsteps)
    j = lim_mass(1);
    while j<=lim_mass(2)
        ind = ind+1;
        cars_no = ind;
        obj.Mass_car = j;
        obj.Mass_driver = mass_driver;
        obj.Mass = j+mass_driver;
        obj.PowerTrain.max_velocity = i;
        obj.fuel_type = 'e85';
        cars_comp{ind} = obj;
        car = contestant(sprintf('Car No.: %d',cars_no),cars_comp{ind});
        comp = comp.addCompetitor(car);
        write_log(sprintf('Car No.: %d was added to the competition',...
           cars_no)); 
       j = j + deltaj;
        
    end           
end
write_log(sprintf('All cars where successfully added to the competition.'));
mass_comp_cars = [];
maxvel_comp_cars = [];
comp_points_cars = [];
comp_used_energy = [];
i = 0;
while i < steps^2   
    i = i+1;
    mass_comp_cars(i,1)= comp.competitors(i,1).car_parameter.Mass;
    maxvel_comp_cars(i,1) =comp.competitors(i,1).car_parameter.PowerTrain.max_velocity*3.6;    
end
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
saveFig('concept_comparison_competition_energy_consumption_FSG');
i = 0;
while i < steps^2   
    i = i+1;
    comp_points_cars(i,1) = comp.competitors(i,1).total_points;
    comp_used_energy(i,1)= -comp.competitors(i,1).energy_consumption;
end

figure();
% <<<<<<< Updated upstream
[xi,yi] = meshgrid(lim_mass(1):0.01:lim_mass(2),...
    lim_vmax(1)*3.6:0.01:lim_vmax(2)*3.6);
F = scatteredInterpolant(mass_comp_cars,maxvel_comp_cars,comp_points_cars);
% =======
[xi,yi] = meshgrid(lim_mass(1):0.1:lim_mass(2),...
    lim_vmax(1)*3.6:0.1:lim_vmax(2)*3.6);
F = scatteredInterpolant(mass_comp_cars,maxvel_comp_cars,comp_points_cars,'natural','nearest');
% >>>>>>> Stashed changes
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Mass Car [kg]');
ylabel('Limited Velocity [km/h]');
title('Dynamic Points');

figure();
% <<<<<<< Updated upstream
[xi,yi] = meshgrid(lim_mass(1):0.01:lim_mass(2),...
    min(comp_used_energy):0.01:max(comp_used_energy));
F = scatteredInterpolant(mass_comp_cars,comp_used_energy,comp_points_cars);
% =======
[xi,yi] = meshgrid(lim_mass(1):0.1:lim_mass(2),...
    min(comp_used_energy):0.1:max(comp_used_energy));
F = scatteredInterpolant(mass_comp_cars,comp_used_energy,comp_points_cars,'natural','nearest');
% >>>>>>> Stashed changes
zi = F(xi,yi);
contourf(xi,yi,zi,'ShowText','on');

xlabel('Mass Car [kg]');
ylabel('Energy Consumed [kwh]');
title('Dynamic Points Overall');

end






