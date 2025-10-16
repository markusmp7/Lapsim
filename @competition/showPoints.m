function obj = showPoints(obj)

endurancep = [];
efficiencyp = [];
skidpadp = [];
autoxp = [];
accelp = [];

endurancet = [];
energy = [];
skidpadt = [];
autoxt = [];
accelt = [];
totalp = [];

names = {};

for i = 1:1:length(obj.competitors)
    endurancep = [endurancep; obj.competitors(i).endurance_points];
    efficiencyp = [efficiencyp; obj.competitors(i).efficiency_points];
    autoxp = [autoxp; obj.competitors(i).autox_points];
    skidpadp = [skidpadp; obj.competitors(i).skidpad_points];
    accelp = [accelp; obj.competitors(i).accel_points];
    
    endurancet = [endurancet; obj.competitors(i).endurance_time];
    energy = [energy; -obj.competitors(i).energy_consumption];
    autoxt = [autoxt; obj.competitors(i).autox_time];
    skidpadt = [skidpadt; obj.competitors(i).skidpad_time];
    accelt = [accelt; obj.competitors(i).accel_time];
    
    names{end+1} = obj.competitors(i).name;
    
    obj.competitors(i).total_points = obj.competitors(i).endurance_points...
        +  obj.competitors(i).autox_points + obj.competitors(i).skidpad_points...
        + obj.competitors(i).efficiency_points+ obj.competitors(i).accel_points;
    totalp = [totalp; obj.competitors(i).total_points];
end

obj.points = table(names',totalp,endurancep,efficiencyp,autoxp,skidpadp,endurancet,energy,autoxt,skidpadt,accelt);
disp(obj.points);

obj.points_for_bar = [totalp'; endurancep';efficiencyp';autoxp';skidpadp';accelp'];
bar(obj.points_for_bar);
xticklabels({'Total','Endurance','Efficiency','Auto Cross', 'Skidpad','Acceleration'});

competitors = {};
for i= 1:1:length(obj.competitors)
    competitors{end+1} = obj.competitors(i).name;
end
legend(competitors');
ylabel('Points');
end