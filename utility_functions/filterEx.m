function [ex] = filterEx(ex,b,a)

    ex.speed = filtfilt(b,a,ex.speed);
    ex.yaw_rate = filtfilt(b,a,ex.yaw_rate);
    ex.accy = filtfilt(b,a,ex.accy);
    ex.accx = filtfilt(b,a,ex.accx);
    ex.track = cTrack(ex.speed*3.6, ex.yaw_rate , 125);
end