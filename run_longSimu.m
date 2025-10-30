clc;clear all; close all;
saveflg = 0;
%% Load Files
% Load wave profile
load('Palau_data_desal.mat');
% Load Lookup Table
load('interpolation_data_desal.mat');
%%
Dither_Period = 400;
Dither_Delay = 100;

H_grid = [0.5, 1, 1.5, 2,2.5,3]; 
T_grid = [6, 8, 10, 12,14];  

D_matx = [0.2, 0.2, 0.2, 0.3, 0.3;   
          0.2, 0.1, 0.1, 0.2, 0.2;   
          0.3, 0.3, 0.1, 0.2, 0.2;   
          0.4, 0.2, 0.3, 0.2, 0.2;
          0.4, 0.2, 0.3, 0.2, 0.3;
          0.4, 0.2, 0.4, 0.2, 0.2]; 

stopTime = 1800*1440;
longSimOut = sim('longSimu_colored_noise.slx');
longSimOutLog = longSimOut.logsout;
if saveflg
    save('monthLong_large_contour.mat','longSimOutLog');
end
