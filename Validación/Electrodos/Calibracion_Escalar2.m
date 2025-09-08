clear all; close all; clc;

% Lista de archivos
filePaths = {
    'Pruebas\Juan\Conductancia_PRUEBA2_20241122-01_39_41_PM.txt',
    'Pruebas\Juan\Conductancia_PRUEBA3_20241122-01_42_55_PM.txt',
    'Pruebas\Juan\Conductancia_PRUEBA4_20241122-01_46_29_PM.txt',
    'Pruebas\Juan\Conductancia_JUAN1_20241125-01_08_58_PM.txt',
    'Pruebas\Juan\Conductancia_JUAN2_20241125-01_11_27_PM.txt',
    'Pruebas\Juan\Conductancia_JUAN5_20241125-01_30_39_PM.txt',
    'Pruebas\Juan\Conductancia_JUAN7_20241125-01_41_10_PM.txt'

};

delimiterIn = ','; % Delimitador
headerlinesIn = 0; % Número de encabezados en el archivo

% Inicializar vectores para almacenar datos combinados
all_eda_traditional = [];
all_eda_ink = [];

% Procesar cada archivo
for k = 1:length(filePaths)
    % Cargar datos
    data = importdata(filePaths{k}, delimiterIn, headerlinesIn);
    
    % Extraer señales
    eda1 = data(:, 2); % Electrodo tradicional
    eda2 = data(:, 3); % Electrodo de tinta
    
    % Concatenar datos en los vectores combinados
    all_eda_traditional = [all_eda_traditional; eda1];
    all_eda_ink = [all_eda_ink; eda2];
end

% Calcular promedios de los datos combinados
mean_eda_traditional = mean(all_eda_traditional);
mean_eda_ink = mean(all_eda_ink);

% Ajuste escalar
k_scale = mean_eda_traditional / mean_eda_ink;
all_eda_ink_scaled = k_scale * all_eda_ink;

% Ajuste escalar y desplazamiento
X = [all_eda_ink, ones(size(all_eda_ink))];
params = (X' * X) \ (X' * all_eda_traditional); % Resolviendo por mínimos cuadrados
k_comb = params(1); % Factor de escala
b_comb = params(2); % Factor de desplazamiento
all_eda_ink_combined = k_comb * all_eda_ink + b_comb;

% Ajuste polinómico
grado = 2; % Grado del polinomio
coef = polyfit(all_eda_ink, all_eda_traditional, grado);
all_eda_ink_poly = polyval(coef, all_eda_ink);

% Visualización
figure;
subplot(4, 1, 1);
plot(all_eda_traditional, 'b');
hold on;
plot(all_eda_ink, 'r');
hold off;
title('EDA Signals Combined');
xlabel('Samples');
ylabel('EDA (µS)');
legend('Traditional electrode', 'Ink electrode');

subplot(4, 1, 2);
plot(all_eda_traditional, 'b');
hold on;
plot(all_eda_ink_scaled, 'r');
hold off;
title('Calibration Result - Scale Factor');
xlabel('Samples');
ylabel('EDA (µS)');
legend('Traditional electrode', 'Ink electrode');

subplot(4, 1, 3);
plot(all_eda_traditional, 'b');
hold on;
plot(all_eda_ink_combined, 'r');
hold off;
title('Calibration Result - Combined Adjustment');
xlabel('Samples');
ylabel('EDA (µS)');
legend('Traditional electrode', 'Ink electrode');

subplot(4, 1, 4);
plot(all_eda_traditional, 'b');
hold on;
plot(all_eda_ink_poly, 'r');
hold off;
title('Calibration Result - Polynomial Adjustment');
xlabel('Samples');
ylabel('EDA (µS)');
legend('Traditional electrode', 'Ink electrode');

% Mostrar resultados en la consola
disp('Resultados de calibración:');
disp(['Media (Traditional): ', num2str(mean_eda_traditional)]);
disp(['Media (Ink): ', num2str(mean_eda_ink)]);
disp(['Factor de escala (k): ', num2str(k_scale)]);
disp(['Ajuste combinado - k: ', num2str(k_comb), ', b: ', num2str(b_comb)]);
disp(['Coeficientes polinómicos: ', num2str(coef)]);
