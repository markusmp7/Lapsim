function [comp,iges_comp_cars] = plotGearRatioCompetititonPoints(comp_car,competition,steps,i_min,i_max )
%PLOT3DSENS_MASS_MAXVEL Summary of this function goes here
%   Detailed explanation goes here
comp = competition;
lim_vmax = Inf;
lim_iges = [i_min,i_max];
nsteps = steps;
laptime = [];
ind =1;
cars_comp = {};
cars_no = 0;
energy = [];
car = comp_car;

%par = parameters;

j = 0;
 i = linspace(lim_iges(1),lim_iges(2),nsteps);
    j = lim_iges(1);
    while ind<nsteps+1

        cars_no = ind;
        j = i(ind);
        PowerTrain.GearRatio = j; 
        inertia_tire = car.inertia_tire;
        inertia_rim = car.inertia_rim; 
        PowerTrain.inertia_rotor = car.PowerTrain.inertia_rotor;
        PowerTrain.DrivenWheels = car.PowerTrain.DrivenWheels;
        tire_radius = car.tire_radius;
        Mass = car.Mass+ind*0.4; %added weight 800g pro übersetzung mehr
        car.Mass = car.Mass+ind*0.4;

        car.PowerTrain.GearRatio = j;
        car.PowerTrain.inertia_red = inertia_tire+inertia_rim+PowerTrain.inertia_rotor*PowerTrain.GearRatio^2;
        PowerTrain.inertia_red =car.PowerTrain.inertia_red;
        car.PowerTrain.lambda_drivetrain = 1 + (4 - sum(PowerTrain.DrivenWheels))*(inertia_rim + inertia_tire)/(tire_radius^2*Mass)+(sum(PowerTrain.DrivenWheels))*((inertia_rim + inertia_tire)/(tire_radius^2*Mass)+(PowerTrain.inertia_red)/(tire_radius^2*Mass));
        car.PowerTrain.max_velocity = lim_vmax;
        car.fuel_type = 'e85';
        cars_comp{ind} = car;
        vehicle = contestant(sprintf('Car No.: %d',cars_no),cars_comp{ind});
        comp = comp.addCompetitor(vehicle);
        write_log(sprintf('Car No.: %d was added to the competition',...
           cars_no));
        ind = ind+1;
    end           

write_log(sprintf('All cars where successfully added to the competition.'));
iges_comp_cars = [];
comp_points_cars = [];
comp_used_energy = [];
i = 0;
while i < steps   
    i = i+1;
    iges_comp_cars(i,1)= comp.competitors(i,1).car_parameter.PowerTrain.GearRatio; 
end
write_log(sprintf('Starting simulation of competition.'));
comp = comp.calculateEndurance();
comp = comp.calculateAutoX();
comp = comp.calculateSkidPad();
comp = comp.calculateEfficiencyE();
comp = comp.calculateAccel();
write_log(sprintf('Finished competition simulation.'));

i = 1;
while i < nsteps+1 
    comp_points_cars(i,1) = comp.competitors(i,1).skidpad_points+comp.competitors(i,1).accel_points+comp.competitors(i,1).autox_points+comp.competitors(i,1).endurance_points+comp.competitors(i,1).efficiency_points;
    comp_used_energy(i,1)= -comp.competitors(i,1).energy_consumption;
    i = i+1;
end

figure();
comp = comp.showPoints();
saveFig('concept_comparison_competition_FSG');

figure();
comp.showEnergyConsumed();
saveFig('concept_comparison_competition_energy_consumption_FSG');


figure();

plot(iges_comp_cars,comp_points_cars);
xlabel('Gear Ratio [-]');
ylabel('Competition Points [-]');
title('Dynamic Points Overall');
meshgrid minor; 
saveFig('GearRatio_sweep_competition_points');

end






