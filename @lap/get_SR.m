function SR = get_SR(Fz, ax, vehicle)
%GET_SR Berechnet das Schlupfverhältnis (Slip Ratio)

%Lade die Reifendaten
filename = fullfile('..', 'parameters', vehicle.tire_name);  % ../parameter/reifendaten.mat
load(filename);  % lädt alle Variablen ins Workspace dieser Funktion

SR = zeros(size(Fz)); % Wird später durch echte Logik ersetzt

end