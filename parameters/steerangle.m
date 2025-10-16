function [ angle ] = steerangle(u, dt)
%give steerangle of one wheel back

 rvrv = dt.rvrk + [ 0; u; 0 ];                                                   % drag link @ rack
 rrcv = dt.rvck - rvrv;                                                         % Vektor von  verdrehtem C' zu Punkt R welcher um u bewegt wurde
 rrcht=rrcv';                                                                   % Verdrehung des Vektores CR um alpha und betha
 rrqk = dt.rvqk-dt.rvrk;                                                        % Vektor RQ
 rcqk = dt.rvqk-dt.rvck;                                                        % Vektor CR
 rcfk = dt.rvfk-dt.rvck;                                                        % Alte Kingpinaxle       
 ecf = rcfk / norm(rcfk);                                                       % Berechnung der Verdrehung ecfecf=3x3Matrix
 ecfecf = ecf*ecf'; 
 a = rrcht*(eye(3,3)-ecfecf)*rcqk;
 b = rrcht*cross(ecf,rcqk);
 c = -( rrcht*ecfecf*rcqk + 0.5*(rrcv'*rrcv + rcqk'*rcqk - rrqk'*rrqk) );
 del=trigon(a,b,c)*180/pi();
 angle=del;

end

