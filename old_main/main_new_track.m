
% Daten manuell kürzen damit eine Runde gefahren wird

gps(diff(gps(:,1))==0 & diff(gps(:,2))==0,:)=[];

lat=deg2rad(gps(:,1));
lon=deg2rad(gps(:,2));
h=zeros(length(gps),1);

[x,y,z]=ell2xyz(lat,lon,h);


x=x-x(1);
y=y-y(1);
z=z-z(1);


fsg21_endurance=racetrack(x,y,z);