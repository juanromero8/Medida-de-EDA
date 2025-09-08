clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;


data1 = importdata('Pruebas\Juan\Conductancia_PRUEBA2_20241122-01_39_41_PM.txt',delimiterIn,headerlinesIn); 
data2 = importdata('Pruebas\Juan\Conductancia_PRUEBA3_20241122-01_42_55_PM.txt',delimiterIn,headerlinesIn); 
data3 = importdata('Pruebas\Juan\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 


data6 = importdata('Pruebas\Juan\Conductancia_JUAN5_20241125-01_30_39_PM.txt',delimiterIn,headerlinesIn); 
data7 = importdata('Pruebas\Juan\Conductancia_JUAN3_20241125-01_18_08_PM.txt',delimiterIn,headerlinesIn); 
data8 = importdata('Pruebas\Juan\Conductancia_JUAN4_20241125-01_19_49_PM.txt',delimiterIn,headerlinesIn);
data9 = importdata('Pruebas\Juan\Conductancia_JUAN6_20241125-01_32_05_PM.txt',delimiterIn,headerlinesIn);
data10 = importdata('Pruebas\Juan\Conductancia_JUAN7_20241125-01_41_10_PM.txt',delimiterIn,headerlinesIn);

t = data10(:,1);
t = t - t(1);
fs = 1/mean(diff(t));
F = round(fs);

eda11 = [data10(:,2)];
eda22 = [data10(1:length(t), 3)]; %datos tinta


% datos_tinta = data1(:,3);
% datos_tinta = [data6(1:length(t), 3)];
datos_tinta = eda22;
eda_ajustado = zeros(size(datos_tinta));
% Aplicar el modelo a cada dato del vector
for i = 1:length(datos_tinta)
%     eda_ajustado(i) = (873292.325 * datos_tinta(i)^2) + (10.78824246 *datos_tinta(i)) - 4.380958987e-05;
%     eda_ajustado(i) = (0.26924 *datos_tinta(i)) + 1.0188e-05;
    eda_ajustado(i) = (1.8367 *datos_tinta(i));
end

figure(1);
subplot(2,1,1);
plot(t, eda11(1:length(t)),'b');
hold on;
plot(t, eda22(1:length(t)),'r');
title('EDA Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')

subplot(2,1,2);
plot(t,  eda11(1:length(t)), 'b');
hold on;
plot(t,  eda_ajustado(1:length(t)), 'r');
title('EDA Signal - Adjusted Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')

%% MAE y Coeficiente de determinación R^2
MAE = mean(eda11(1:length(t)) - eda22(1:length(t)))
MAE_ajustado = mean(eda11(1:length(t)) - eda_ajustado(1:length(t)))

% R2 = 1- sum((eda_ajustado(1:length(t)) - eda11(1:length(t))).^2) / sum((eda11(1:length(t)) - mean(eda11(1:length(t)))).^2)



