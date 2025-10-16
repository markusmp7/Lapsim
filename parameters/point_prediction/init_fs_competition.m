clc; 
close all;
%% FS Alpe Adria 2021

number_name = [[26,"Greenteam Uni Stuttgart"];[69,"Superior engineering"];[67,"eForce FEE Prague Formula"];[258,"UPBracing Team"];[94,"E. Stall Esslingen"];[41,"TU Wien Racing"];[45,"BRS Motorsport"];[54,"FSB Racing Team"];[61,"E-Motion Rennteam Aalen"];[46,"Chalmers Formula Student"];[68,"Delta Racing Mannheim electric e.V."];[129,"Lund Formula Student"];[53,"TUG Racing Team"];[91,"STUBA Green Team"];[44,"Einstein Motorsport"];[113,"E-Alge Trento Racing Team"];[179,"Rennschmiede Pforzheim"];[107,"Bern Formula Student"];[49,"High-Voltage Motorsport"];[16,"Formula Student ZHAW"];];
fseast_endurance = xlsread('FSAlpeAdria-E-2021-Endurance.xlsx');
fseast_efficiency = xlsread('FSAlpeAdria-E-2021-Efficiency.xlsx');
fseast_autocross = xlsread('FSAlpeAdria-E-2021-Autocross.xlsx');
fseast_acceleration = xlsread('FSAlpeAdria-E-2021-Acceleration.xlsx');
fseast_skidpad = xlsread('FSAlpeAdria-E-2021-Skidpad.xlsx');
fseast_overall = xlsread('FSAlpeAdria-E-2021-Overall.xlsx');

%% FS Austria 2021
%{
number_name = [[33,"AMZ Racing"];[78,"e-gnition"];[14,"DUT Racing Team"];[27,"GLobal Formula Racing"];[76,"Racetech Racing Team"];[12,"Formula Student Team Tallin"];[34,"Schanzer Racing Electric e. V."];[26,"GreenTeam Uni Stuttgart"];[56,"TU Darmstad Racing Team e.V."];[31,"municHMotorsport E"];[21,"Elefant Racing"];[41,"TUW Racing"];[19,"Lions Racing Team"];[44,"Fast Forest"];[23,"Running Snail Racing Team"];[65,"Scuderia Mensa"];[42,"StarkStrom Augsburg e.V."];[29,"Elbflorace"];];
fseast_endurance = xlsread('FSAustria-E-2021-Endurance.xlsx');
fseast_efficiency = xlsread('FSAustria-E-2021-Efficiency.xlsx');
fseast_autocross = xlsread('FSAustria-E-2021-Autocross.xlsx');
fseast_acceleration = xlsread('FSAustria-E-2021-Acceleration.xlsx');
fseast_skidpad = xlsread('FSAustria-E-2021-Skidpad.xlsx');
fseast_overall = xlsread('FSAustria-E-2021-Overall.xlsx');
%}

%% FS East 2021
%{
number_name = [[33,"AMZ electric"];[78,"e-gnition Hamburg e.V."];[190,"Dynamis PRC"];[153,"TUG Racing Team"];[60,"Strohm und Söhne"];[77,"DHBW Engineering"];[53,"Speeding Scientists Siegen e.V."];[11,"BME Formula Racing Team"];[127,"EPFL Racing Team"];[221,"KA-Racing Electric"];[26,"GreenTeam Uni Stuttgart Electric"];[99,"Ecurie Aix Formula Student Team RWTH Aachen"];[124,"FS Team Tallinn"];[141,"Aristotle University Racing Tean Electric"];[25,"Prom Racing"];[31,"Deefholt Dynamics e.V."];[95,"E.Stall Esslingen"];[42,"Fast Forest Electric"];[122,"Formula Electric Belgium"];[54,"FSB Racing Team"];[185,"Race UP Electric"];[253,"Raceyard Electric"];[63,"Revolve NTNU"];[90,"STUBA Green Team"];[231,"TUfast e-technology"];[88,"UniPR Racing Team"];[300,"UPBracing Team E"]];
fseast_endurance = xlsread('FSEast-E-2021-Endurance.xlsx');
fseast_efficiency = xlsread('FSEast-E-2021-Efficiency.xlsx');
fseast_autocross = xlsread('FSEast-E-2021-Autocross.xlsx');
fseast_acceleration = xlsread('FSEast-E-2021-Acceleration.xlsx');
fseast_skidpad = xlsread('FSEast-E-2021-Skidpad.xlsx');
fseast_overall = xlsread('FSEast-E-2021-Overall.xlsx');
%}

%% Programm
nnc = size(number_name);
for i = 1 : nnc(1,1)
    for en = 1 : nnc(1,1)
        if fseast_endurance(en,1) == str2double(number_name(i,1))
            endurance_array(i).name = number_name(i,2);
            endurance_array(i).number = fseast_endurance(en,1);
            endurance_array(i).time = fseast_endurance(en,3);
            endurance_array(i).score = fseast_endurance(en,4);
            endurance_array(i).place = fseast_endurance(en,5);
            break
        end
    end
    for ef = 1 : nnc(1,1)
        if fseast_efficiency(ef,1) == str2double(number_name(i,1))
            efficiency_array(i).name = number_name(i,2);
            efficiency_array(i).number = fseast_efficiency(ef,1);
            efficiency_array(i).score = fseast_efficiency(ef,3);
            efficiency_array(i).place = fseast_efficiency(ef,4);
            break
        end
    end
    for au = 1 : nnc(1,1)
        if fseast_autocross(au,1) == str2double(number_name(i,1))
            autocross_array(i).name = number_name(i,2);
            autocross_array(i).number = fseast_autocross(au,1);
            autocross_array(i).time = fseast_autocross(au,3);
            autocross_array(i).score = fseast_autocross(au,4);
            autocross_array(i).place = fseast_autocross(au,5);
            break
        end
    end
    for ac = 1 : nnc(1,1)
        if fseast_acceleration(ac,1) == str2double(number_name(i,1))
            acceleration_array(i).name = number_name(i,2);
            acceleration_array(i).number = fseast_acceleration(ac,1);
            acceleration_array(i).time = fseast_acceleration(ac,3);
            acceleration_array(i).speed = fseast_acceleration(ac,4);
            acceleration_array(i).score = fseast_acceleration(ac,5);
            acceleration_array(i).place = fseast_acceleration(ac,6);
            break
        end
    end
    for sk = 1 : nnc(1,1)
        if fseast_skidpad(sk,1) == str2double(number_name(i,1))
            skidpad_array(i).name = number_name(i,2);
            skidpad_array(i).number = fseast_skidpad(sk,1);
            skidpad_array(i).time = fseast_skidpad(sk,3);
            skidpad_array(i).score = fseast_skidpad(sk,4);
            skidpad_array(i).place = fseast_skidpad(sk,5);
            break
        end
    end
    for ov = 1 : nnc(1,1)
        if fseast_overall(ov,1) == str2double(number_name(i,1))
            overall_array(i).name = number_name(i,2);
            overall_array(i).number = fseast_overall(ov,1);
            overall_array(i).score = fseast_overall(ov,3);
            overall_array(i).place = fseast_overall(ov,4);
            break
        end
    end
end

%% FS Init
new_fscompetition = fscompetition('FSEast-2021',init_overall(overall_array),init_acceleration(acceleration_array),init_skidpad(skidpad_array),init_autocross(autocross_array),init_endurance(endurance_array),init_efficiency(efficiency_array));
%% Functions
function [out] = init_endurance(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        time = array(index).time;
        score = array(index).score;
        place = array(index).place;
        car1(index) = fscar(fscompetitionenum.ENDURANCE,number,name,time,0,score,place);
    end
    out = car1;
end
function [out] = init_efficiency(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        score = array(index).score;
        place = array(index).place;
        car2(index) = fscar(fscompetitionenum.EFFICIENCY,number,name,0,0,score,place);
    end
    out = car2;
end
function [out] = init_autocross(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        time = array(index).time;
        score = array(index).score;
        place = array(index).place;
        car3(index) = fscar(fscompetitionenum.AUTOCROSS,number,name,time,0,score,place);
    end
    out = car3;
end
function [out] = init_skidpad(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        time = array(index).time;
        score = array(index).score;
        place = array(index).place;
        car4(index) = fscar(fscompetitionenum.SKIDPAD,number,name,time,0,score,place);
    end
    out = car4;
end
function [out] = init_acceleration(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        time = array(index).time;
        speed = array(index).speed;
        score = array(index).score;
        place = array(index).place;
        car5(index) = fscar(fscompetitionenum.ACCELERATION,number,name,time,speed,score,place);
    end
    out = car5;
end
function [out] = init_overall(array)
    as = size(array);
    for index = 1 : as(1,2)
        number = array(index).number;
        name = array(index).name;
        score = array(index).score;
        place = array(index).place;
        car6(index) = fscar(fscompetitionenum.OVERALL,number,name,0,0,score,place);
    end
    out = car6;
end