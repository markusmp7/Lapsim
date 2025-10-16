% gps(:,1)=latitude
% gps(:,2)=longitude
% Daten manuell kürzen damit eine Runde gefahren wird

rawx=6378000*(cos(deg2rad(gps(:,2))).*cos(deg2rad(gps(:,1))));%6378000m = Erdradius
rawy=6378000*(cos(deg2rad(gps(:,2))).*sin(deg2rad(gps(:,1))));
rawx=rawx-rawx(1);
rawy=rawy-rawy(1);
rawz=zeros(length(rawx),1);
%%
fsa21autox=racetrack(rawx,rawy,rawz);