clear all; close all; clc;

% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data1 = importdata('Pruebas\Juan\Conductancia_PRUEBA2_20241122-01_39_41_PM.txt',delimiterIn,headerlinesIn); 
data2 = importdata('Pruebas\Juan\Conductancia_PRUEBA3_20241122-01_42_55_PM.txt',delimiterIn,headerlinesIn); 
data3 = importdata('Pruebas\Juan\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 
data4 = importdata('Pruebas\Juan\Conductancia_JUAN1_20241125-01_08_58_PM.txt',delimiterIn,headerlinesIn); 
data5 = importdata('Pruebas\Juan\Conductancia_JUAN2_20241125-01_11_27_PM.txt',delimiterIn,headerlinesIn); 
% data3 = importdata('Pruebas\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 
% data3 = importdata('Pruebas\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 
% data3 = importdata('Pruebas\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 

% Sincronizar tiempos
t1 = data1(:,1); t1 = t1 - t1(1);
t2 = data2(:,1); t2 = t2 - t2(1);
t3 = data3(:,1); t3 = t3 - t3(1);
t4 = data4(:,1); t4 = t4 - t4(1);
t5 = data5(:,1); t5 = t5 - t5(1);
% t3 = data3(:,1); t3 = t3 - t3(1);

% Obtener las señales correspondientes
eda1_1 = data1(:,2); % Electrodo tradicional - prueba 1
eda2_1 = data1(:,3); % Electrodo de tinta - prueba 1

eda1_2 = data2(:,2); % Electrodo tradicional - prueba 2
eda2_2 = data2(:,3); % Electrodo de tinta - prueba 2

eda1_3 = data3(:,2); % Electrodo tradicional - prueba 3
eda2_3 = data3(:,3); % Electrodo de tinta - prueba 3

eda1_4 = data4(:,2); % Electrodo tradicional - prueba 2
eda2_4 = data4(:,3); % Electrodo de tinta - prueba 2

eda1_5 = data5(:,2); % Electrodo tradicional - prueba 3
eda2_5 = data5(:,3); % Electrodo de tinta - prueba 3

% Concatenar las señales para un ajuste global
eda1_combined = [eda1_1; eda1_2; eda1_3; eda1_4; eda1_5]; % Electrodo tradicional combinado
eda2_combined = [eda2_1; eda2_2; eda2_3; eda2_4; eda2_5]; % Electrodo de tinta combinado

% Ajuste global: modelo polinómico de segundo grado
grado = 3; % Cambiar según lo necesario
coef_global = polyfit(eda2_combined, eda1_combined, grado);

% Generar señales ajustadas
eda2_adjusted = polyval(coef_global, eda2_combined);
% eda2_adjusted = polyval(coef_global, eda2_1);

% Visualización de resultados
figure;
subplot(2,1,1);
plot(eda1_combined, 'b', 'DisplayName', 'Electrodo Tradicional');
hold on;
plot(eda2_combined, 'g', 'DisplayName', 'Electrodo de Tinta (Original)');
plot(eda2_adjusted, 'r', 'DisplayName', 'Electrodo de Tinta (Ajustado)');
xlabel('Muestras');
ylabel('Conductancia');
legend;
title('Comparación de Señales');

subplot(2,1,2);
plot(eda1_combined - eda2_adjusted, 'k', 'DisplayName', 'Error de Ajuste');
xlabel('Muestras');
ylabel('Error');
legend;
title('Error Entre las Señales Ajustadas y Tradicionales');
grid on;

% Métricas de ajuste
RMSE = sqrt(mean((eda1_combined - eda2_adjusted).^2));
disp(['RMSE Global: ', num2str(RMSE)]);



