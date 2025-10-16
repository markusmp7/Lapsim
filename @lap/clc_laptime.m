function laptime = clc_laptime(obj,vel)
laptime = sum(obj.track.u./vel);
end