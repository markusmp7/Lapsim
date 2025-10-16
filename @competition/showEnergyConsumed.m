function obj = showEnergyConsumed(obj)
energy = [];

names = {};

for i = 1:1:length(obj.competitors)
    energy = [energy; -obj.competitors(i).energy_consumption];
    names{end+1} = obj.competitors(i).name;
end


bar(energy);
xticklabels(names);
ylabel('Energy Consumed');
end