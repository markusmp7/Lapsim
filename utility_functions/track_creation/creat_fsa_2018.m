clc; clear all; close all;
load('fsa_ex_log_data.mat');

fsa_2018 = racetrack(ex.track(:,1),ex.track(:,2));
fsa_2018.name = 'FSA 2018';
clear ex;
save('fsa_2018');
