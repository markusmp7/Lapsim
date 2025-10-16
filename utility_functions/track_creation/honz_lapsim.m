clear all; close all; clc;
run('matlab_settings.m');
addpath('track_creation');
load('fsa_18_short');

sim = lapsim();
tankia2018 = loaddefaultparameters('TANKIA2018');
lap_fsa_short = sim.simulate(tankia2018,fsa_18_short);