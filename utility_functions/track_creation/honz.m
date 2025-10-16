%% fürn honz den schwonz
clc; clear all; close all;
% sim = lapsim();
% tankia2018 = loaddefaultparameters('TANKIA2018');
llim = 1;
ulim = 2000;

load('fsa_ex_log_data.mat');
scatter(ex.track(1:ulim,1),ex.track(1:ulim,2));

fsa_18_short = racetrack(ex.track(1:ulim,1),ex.track(1:ulim,2));