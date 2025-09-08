clear all; close all; clc;
% Archivo EDA_JDRA
% clear all; close all; clc;
delimiterIn = ',';
headerlinesIn = 0;

%Juan
% data = importdata('Juan\Conductancia_JUANNNN_20240912-11_49_14_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN_DER_20240926-01_36_27_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN_DER2_20240926-01_40_28_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN_IZQ_20240926-01_54_47_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN_IZQ2_20240926-01_58_34_PM.txt',delimiterIn,headerlinesIn);

%Marina
% data = importdata('Marina\Conductancia_MARINA_DER_20240927-11_05_54_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Marina\Conductancia_MARINA_DER2_20240927-11_07_33_AM.txt',delimiterIn,headerlinesIn);
data = importdata('Marina\Conductancia_MARINA_IZQ_20240927-11_12_44_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Marina\Conductancia_MARINA_IZQ2_20240927-11_15_06_AM.txt',delimiterIn,headerlinesIn);

%Daniel
% data = importdata('Daniel\Conductancia_DANIEL_DER1_20240930-11_40_51_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Daniel\Conductancia_DANIEL_DER2_20240930-11_42_37_AM.txt',delimiterIn,headerlinesIn); 
% data = importdata('Daniel\Conductancia_DANIEL_IZQ1_20240930-11_47_17_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Daniel\Conductancia_DANIEL_IZQ2_20240930-11_48_49_AM.txt',delimiterIn,headerlinesIn);

%Juliana
% data = importdata('Juliana\Conductancia_JULIANA_DER1_20240930-11_57_29_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\Conductancia_JULIANA_DER2_20240930-11_59_00_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\Conductancia_JULIANA_IZQ1_20240930-12_04_54_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\Conductancia_JULIANA_IZQ2_20240930-12_06_25_PM.txt',delimiterIn,headerlinesIn);

%Javi
% data = importdata('Javi\Conductancia_JAVI_DER1_20240930-01_48_38_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Javi\Conductancia_JAVI_DER2_20240930-01_50_50_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Javi\Conductancia_JAVI_IZQ1_20240930-01_57_37_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Javi\Conductancia_JAVI_IZQ2_20240930-01_59_03_PM.txt',delimiterIn,headerlinesIn);

%Sebas
% data = importdata('Sebas\Conductancia_SEBAS_DER1_20240930-03_10_28_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebas\Conductancia_SEBAS_DER2_20240930-03_13_24_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebas\Conductancia_SEBAS_IZQ1_20240930-03_16_05_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebas\Conductancia_SEBAS_IZQ2_20240930-03_17_50_PM.txt',delimiterIn,headerlinesIn);

% data = importdata('Conductancia_prueba3_izq_20241004-11_17_59_AM.txt',delimiterIn,headerlinesIn);

% data = importdata('Conductancia_res_270k_20241008-01_52_42_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Conductancia_prueba_270k_20241010-10_15_32_AM.txt',delimiterIn,headerlinesIn);

t = data(:,1);
t = t - t(1);
eda_ac1 = data(:,2);
eda_ac2 = data(:,3);
eda_dc1 = data(:,4);
eda_dc2 = data(:,5);

% eda_ac1 = data(:,2) * 1000000;
% eda_ac2 = data(:,3) * 1000000;
% eda_dc1 = data(:,4) * 1000000;
% eda_dc2 = data(:,5) * 1000000;

eda_ac1 = movmean(eda_ac1,20)* 1000000;
eda_ac2 = movmean(eda_ac2,20)* 1000000;
eda_dc1 = movmean(eda_dc1,20)* 1000000;
eda_dc2 = movmean(eda_dc2,20)* 1000000;

fs = 1/mean(diff(t));
F = round(fs);

figure(1);
subplot(2,2,1);
plot(t,eda_ac1,'b');
title('AC 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,2);
plot(t,eda_ac2,'b');
title('AC 2');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,3);
plot(t,eda_dc1,'b');
title('DC 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,4);
plot(t,eda_dc2,'b');
title('DC 2');
xlabel('Time (s)');
ylabel('EDA (µS)');

%% Normalización sobre cero
eda_dc1_normalizado = eda_dc1 - mean(eda_dc1);
eda_dc2_normalizado = eda_dc2 - mean(eda_dc2);
eda_ac1_normalizado = eda_ac1 - mean(eda_ac1);
eda_ac2_normalizado = eda_ac2 - mean(eda_ac2);
% 
figure(2)
subplot(2,1,1);
plot(t,eda_dc1,'b');
hold on;
plot(t,eda_ac1,'r');
hold off;
title('Original EDA Signal - Channel 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('DC','AC');
subplot(2,1,2);
plot(t,eda_dc1_normalizado,'b');
hold on;
plot(t,eda_ac1_normalizado,'r');
hold off
title('Standardized EDA Signal - Channel 1');
xlabel('Time (s)');
ylabel('Standardized EDA');
legend('DC','AC');
% 
figure(3)
subplot(2,1,1);
plot(t,eda_dc2,'b');
hold on;
plot(t,eda_ac2,'r');
hold off;
title('Original EDA Signal - Channel 2');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('DC','AC');
subplot(2,1,2);
plot(t,eda_dc2_normalizado,'b');
hold on;
plot(t,eda_ac2_normalizado,'r');
hold off
title('Standardized EDA Signal - Channel 2');
xlabel('Time (s)');
ylabel('Standardized EDA');
legend('DC','AC');








