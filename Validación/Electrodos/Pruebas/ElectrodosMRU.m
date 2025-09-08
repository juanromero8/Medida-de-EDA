clear all; close all; clc;
%
delimiterIn = ',';
headerlinesIn = 0;

%Juan
% data = importdata('Juan\Conductancia_JDRA1_20241126-11_25_32_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JDRA2_20241126-11_27_08_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JDRA3_20241126-11_29_01_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN3_20241125-01_18_08_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN3_20241127-01_23_56_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\Conductancia_JUAN4_20241127-01_25_32_PM.txt',delimiterIn,headerlinesIn);
data = importdata('Juan\Conductancia_JUAN7_20241125-01_41_10_PM.txt',delimiterIn,headerlinesIn);

%Daniel
% data = importdata('Daniel\Conductancia_DANIEL1_20241127-01_39_43_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Daniel\Conductancia_DANIEL3_20241126-02_02_53_PM.txt',delimiterIn,headerlinesIn);

%Sebas
% data = importdata('Sebas\Conductancia_SEBAS1_20241127-01_54_12_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebas\Conductancia_SEBAS4_20241127-02_01_52_PM.txt',delimiterIn,headerlinesIn);


t = data(:,1);
fs = 1/mean(diff(t));
F = round(fs);

eda1 = [data(:,2)]; %electrodos normales
eda2 = [data(1:length(t), 3)]; %datos tinta

eda1 = eda1 * 1000000;
eda2 = eda2 * 1000000;
eda2 = smoothdata(eda2,'rlowess','SmoothingFactor',0.05);
% eda1 = smoothdata(eda1,'rlowess','SmoothingFactor',0.05);
eda2 = eda2 + 1;

figure(1);
plot(t, eda1(1:length(t)),'b');
hold on;
plot(t, eda2(1:length(t)),'r');
xlim([t(1) t(end)]);
title('Señal de EDA');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('Electrodo tradicional','Electrodo de tinta')

%% Normalización sobre cero
eda_trad_normalizado = eda1 - mean(eda1);
eda_tinta_normalizado = eda2 - mean(eda2);

% figure(2);
% plot(t, eda_trad_normalizado(1:length(t)),'b');
% hold on;
% plot(t, eda_tinta_normalizado(1:length(t)),'r');
% xlim([t(1) t(end)]);
% title('Señal de EDA normalizadas');
% xlabel('Tiempo (segundos)');
% ylabel('EDA (µS)');
% legend('Electrodo tradicional','Electrodo de tinta')

figure(3);
subplot(2,1,1);
plot(t, eda1(1:length(t)),'b');
hold on;
plot(t, eda2(1:length(t)),'r');
xlim([t(1) t(end)]);
title('Señales de EDA');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('Electrodos tradicionales','Electrodos de tinta')

subplot(2,1,2);
plot(t, eda_trad_normalizado(1:length(t)),'b');
hold on;
plot(t, eda_tinta_normalizado(1:length(t)),'r');
xlim([t(1) t(end)]);
title('Señales de EDA normalizadas');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('Electrodos tradicionales','Electrodos de tinta')

%Valores medios de conductancia
tradicional_media = mean(abs(eda_trad_normalizado))
tinta_media = mean(abs(eda_tinta_normalizado))

%MAE
MAE = mean(abs(eda_trad_normalizado - eda_tinta_normalizado));

% Cálculo de la desviación estándar de las diferencias
diferencias = abs(eda_trad_normalizado - eda_tinta_normalizado);
Desviacion = std(diferencias);

% Cálculo del coeficiente de correlación de Pearson
r = corr(eda_trad_normalizado(:), eda_tinta_normalizado(:));

% Cálculo de correlación de Spearman
[rho, pval] = corr(eda_trad_normalizado(:), eda_tinta_normalizado(:), 'Type', 'Spearman');

% Mostrar resultados
fprintf('MAE: %.4f\n', MAE);
fprintf('Desviación estándar de las diferencias: %.4f\n', Desviacion);
fprintf('Coeficiente de correlación de Pearson: %.4f\n', r);
fprintf('Coeficiente de correlación de Spearman: %.4f\n', rho);
fprintf('Valor p: %.4f\n', pval);


