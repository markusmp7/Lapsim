%% Create Engine.mat file

% %Eingabedaten
% Manufactor = 'KTM';
% M_max=45;           %Maximales Drehmoment
% M_n_max=8;       %Moment bei maximaler Drehzahl, Dauerstillstandsmoment
% n_max=14000;        %maximale Drehzahl, mechanisch zulässige Drehzahl
% n_M_max=10000;      %Drehzahl bis zu der man maximales Moment nutzen kann, Bemessungsdrehzahl
% Efficiency=0.96;       %Wirkungsgrad, wenn keine Efficiency Matrix vorhanden wie bei vgl Fischer.mat

%Eingabedaten
Manufactor = 'fischer';
M_max=29;           %Maximales Drehmoment
M_n_max=29;       %Moment bei maximaler Drehzahl, Dauerstillstandsmoment
n_max=20000;        %maximale Drehzahl, mechanisch zulässige Drehzahl
n_M_max=20000;      %Drehzahl bis zu der man maximales Moment nutzen kann, Bemessungsdrehzahl
Efficiency=0.95;       %Wirkungsgrad, wenn keine Efficiency Matrix vorhanden wie bei vgl Fischer.mat


%Creating Mat.file
Power_scaling=1;
m_rpm=linspace(0,n_max,9);

for n=1:9
    if m_rpm(n)<=n_M_max
        m_torque(n)=M_max;
    else
        m_torque(n)=((M_n_max-M_max)/(n_max-n_M_max))*(m_rpm(n)-n_max)+M_n_max;
    end
end

for m=1:9   
    torque(:,m)=linspace(1,M_max,18);
end

for k=1:18
     rpm(k,:)=m_rpm;
end

m_torque(1)=0;
efficiency=Efficiency*ones(18,9);


save([Manufactor,'.mat'],'efficiency','m_rpm','m_torque','Power_scaling','rpm','torque');
clear