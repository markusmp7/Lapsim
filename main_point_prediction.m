clc; 
close all;
clear all;

%% INIT
run('matlab_settings');

% initialize lapsim object 
sim = lapsim();

%% FS EAST DATA
%{
fs_comp = load('FSEast-E-2021-Results');
fs_tracks.endurance = 'fseast21_endurance';
fs_tracks.autocross = 'fseast21_autox';
fs_tracks.acceleration = 'none';
fs_tracks.efficency = 'none';
fs_tracks.skidpad = 'skidpad';
car = 'ev_4WD_PT19';
%}
%% FS AUSTRIA DATA
%%%{
fs_comp = load('FSAustria-E-2021-Results');
fs_tracks.endurance = 'none';
fs_tracks.autocross = 'none';
fs_tracks.acceleration = 'none';
fs_tracks.efficency = 'none';
fs_tracks.skidpad = 'skidpad';
car = 'PT21_AWD_Tankia24_noPG';
%%%}

%% FS Alpe Adria DATA
%{
fs_comp = load('FSAlpeAdria-E-2021-Results');
fs_tracks.endurance = 'none';
fs_tracks.autocross = 'none';
fs_tracks.acceleration = 'none';
fs_tracks.efficency = 'none';
fs_tracks.skidpad = 'skidpad';
car = 'ev_4WD_PT19';
%}

%% FS Italy DATA
%{
fs_comp = load('FSItaly-E-2021-Results');
fs_tracks.endurance = 'none';
fs_tracks.autocross = 'none';
fs_tracks.acceleration = 'none';
fs_tracks.efficency = 'none';
fs_tracks.skidpad = 'skidpad';
car = 'ev_4WD_PT19';
%}

%% Program 
fs_result = resultsim(sim,fs_comp,fs_tracks,car);
fs_result = fs_result.startsim();
fs_result = fs_result.calcpoints();
fs_result.showresult();