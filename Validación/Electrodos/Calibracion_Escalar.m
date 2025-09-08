clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;


data1 = importdata('Pruebas\Juan\Conductancia_PRUEBA2_20241122-01_39_41_PM.txt',delimiterIn,headerlinesIn); 
data2 = importdata('Pruebas\Juan\Conductancia_PRUEBA3_20241122-01_42_55_PM.txt',delimiterIn,headerlinesIn); 
data3 = importdata('Pruebas\Juan\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 


t = data3(:,1);
t = t - t(1);
fs = 1/mean(diff(t));
F = round(fs);

eda1 = data3(:,2); %Electrodo tradicional
eda2 = data3(:,3); %Electrodo de tinta

%Promedios de las señales
eda_tra = mean(eda1);
eda_tin = mean(eda2);

%Ajuste escalar
k = eda_tra / eda_tin;
eda_tin_ajustada = k * eda2;

%Ajuste escalar y desplazamiento
X = [eda2, ones(size(eda2))];
params = (X'*X) \ (X' * eda1); %Resolviendo por mínimos cuadrados
k_comb = params(1); %Factor de escala
b_comb = params(2); %Factor de desplazamiento
eda_tin_ajustada2 = k_comb * eda2 + b_comb;

%Ajuste polinómico
grado = 1;
coef = polyfit(eda2, eda1, grado);
eda_tin_ajustada3 = polyval(coef, eda2);

%Visualización
figure(1);
subplot(4,1,1);
plot(t,eda1,'b');
hold on;
plot(t,eda2,'r');
hold off;
title('EDA Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')

subplot(4,1,2);
plot(t,eda1,'b');
hold on;
plot(t,eda_tin_ajustada,'r');
hold off;
title('Calibration Result - Scale Factor');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')

subplot(4,1,3);
plot(t,eda1,'b');
hold on;
plot(t,eda_tin_ajustada2,'r');
hold off;
title('Calibration Result - Combined Adjustment');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')

subplot(4,1,4);
plot(t,eda1,'b');
hold on;
plot(t,eda_tin_ajustada3,'r');
hold off;
title('Calibration Result - Polynomial Adjustment');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Standard electrode','Ink electrode')








