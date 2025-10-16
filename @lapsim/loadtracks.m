function [tracks] = loadtracks(obj, directory)
files = dir([directory,'*.mat']);

temp = racetrack([1;2;3],[1;2;3],[1;1;1]);

for i = 1:numel(files)
    temp = importdata([files(i).folder,'\',files(i).name]);
    tracks.(files(i).name(1:end-4)) = temp.updatedist();
end
obj.tracks = tracks;
end
