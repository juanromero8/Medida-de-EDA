clear all; close all; clc;

% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data1 = importdata('Pruebas\Conductancia_PRUEBA2_20241122-01_39_41_PM.txt',delimiterIn,headerlinesIn); 
data2 = importdata('Pruebas\Conductancia_PRUEBA3_20241122-01_42_55_PM.txt',delimiterIn,headerlinesIn); 
data3 = importdata('Pruebas\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',delimiterIn,headerlinesIn); 
data4 = importdata('Pruebas\Conductancia_JUAN1_20241125-01_08_58_PM.txt',delimiterIn,headerlinesIn); 
data5 = importdata('Pruebas\Conductancia_JUAN2_20241125-01_11_27_PM.txt',delimiterIn,headerlinesIn); 

eda_tinta = [data1(:,3); data2(:,3); data3(:,3); data4(:,3); data5(:,3)]; % Datos del electrodo de tinta
eda_tradicional = [data1(:,2); data2(:,2); data3(:,2); data4(:,3); data5(:,3)]; % Datos del electrodo tradicional
% Normalización de los datos 
eda_tinta_norm = (eda_tinta - min(eda_tinta)) / (max(eda_tinta) - min(eda_tinta));
eda_tradicional_norm = (eda_tradicional - min(eda_tradicional)) / (max(eda_tradicional) - min(eda_tradicional));

% Crear red neuronal
hiddenLayerSize = 10; % Número de neuronas en la capa oculta
net = fitnet(hiddenLayerSize, 'trainlm'); % Red para ajuste (regresión)

% Dividir los datos en entrenamiento, validación y prueba
net.divideParam.trainRatio = 70/100; % 70% para entrenamiento
net.divideParam.valRatio = 15/100;   % 15% para validación
net.divideParam.testRatio = 15/100;  % 15% para prueba

% Entrenar la red neuronal
[net, tr] = train(net, eda_tinta_norm', eda_tradicional_norm'); % Entrenamiento

% Visualizar el rendimiento
figure(1);
plotperform(tr); % Gráfica del rendimiento durante el entrenamiento

% Predicción en los datos de entrada
eda_pred = net(eda_tinta_norm')';

% Desnormalizar la salida (si aplicaste normalización)
eda_pred_desnorm = eda_pred * (max(eda_tradicional) - min(eda_tradicional)) + min(eda_tradicional);

% Evaluar el ajuste
R2 = 1 - sum((eda_tradicional - eda_pred_desnorm).^2) / sum((eda_tradicional - mean(eda_tradicional)).^2);
disp(['R^2 del modelo: ', num2str(R2)]);

% Gráfica de comparación
figure(1);
plot(eda_tradicional, 'b', 'LineWidth', 1.5); hold on;
plot(eda_pred_desnorm, 'r--', 'LineWidth', 1.5);
legend('Real (Electrodo Tradicional)', 'Predicción (Electrodo Tinta)');
xlabel('Muestras');
ylabel('Conductancia (µS)');
title('Comparación entre señales reales y predichas');
grid on;

%% Prueba de la red
data_test = importdata('Pruebas\Conductancia_JUAN3_20241125-01_18_08_PM.txt',delimiterIn,headerlinesIn);
eda_tinta_test = data_test(:,3); % Datos del electrodo de tinta (nuevos)
eda_tradicional_test = data_test(:,2); % Datos del electrodo tradicional (nuevos)

% Normalización de los datos de prueba (usando los límites de los datos de entrenamiento)
eda_tinta_test_norm = (eda_tinta_test - min(eda_tinta)) / (max(eda_tinta) - min(eda_tinta));

% Predicción usando el modelo entrenado
eda_pred_test = net(eda_tinta_test_norm')'; % Aplicar el modelo a los datos de prueba

% Desnormalización de los resultados
eda_pred_test_desnorm = eda_pred_test * (max(eda_tradicional) - min(eda_tradicional)) + min(eda_tradicional);

% Evaluar el ajuste en los datos de prueba
R2_test = 1 - sum((eda_tradicional_test - eda_pred_test_desnorm).^2) / sum((eda_tradicional_test - mean(eda_tradicional_test)).^2);
disp(['R^2 en los datos de prueba: ', num2str(R2_test)]);

% Visualización de resultados
figure(2);
plot(eda_tradicional_test, 'b', 'LineWidth', 1.5); hold on;
plot(eda_pred_test_desnorm, 'r--', 'LineWidth', 1.5);
legend('Real (Electrodo Tradicional)', 'Predicción (Electrodo Tinta)');
xlabel('Muestras');
ylabel('Conductancia (µS)');
title('Comparación entre señales reales y predichas (Datos de Prueba)');
grid on;

% Métricas adicionales (RMSE y MAE)
RMSE_test = sqrt(mean((eda_tradicional_test - eda_pred_test_desnorm).^2));
MAE_test = mean(abs(eda_tradicional_test - eda_pred_test_desnorm));

disp(['RMSE en los datos de prueba: ', num2str(RMSE_test)]);
disp(['MAE en los datos de prueba: ', num2str(MAE_test)]);


