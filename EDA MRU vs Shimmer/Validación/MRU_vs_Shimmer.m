clear all; close all; clc;
%% Archivo Shimmer
% Abrir el archivo binario en modo de lectura

%Sebastian
% fileID = fopen('Sebastian\Shimmer\Shimmer3-9D95_Sebas_Der.bin', 'r');
% fileID = fopen('Sebastian\Shimmer\Shimmer3-9D95_Sebas_Der2.bin', 'r');
% fileID = fopen('Sebastian\Shimmer\Shimmer3-9D95_Sebas_izq.bin', 'r');
% fileID = fopen('Sebastian\Shimmer\Shimmer3-9D95_Sebas_izq2.bin', 'r');

%Marina
% fileID = fopen('Marina\Shimmer\Shimmer3-9D95_Marina_Der.bin', 'r');
% fileID = fopen('Marina\Shimmer\Shimmer3-9D95_Marina_Der2.bin', 'r');
% fileID = fopen('Marina\Shimmer\Shimmer3-9D95_Marina_izq.bin', 'r');
% fileID = fopen('Marina\Shimmer\Shimmer3-9D95_Marina_izq2.bin', 'r');

%Juliana
% fileID = fopen('Juliana\Shimmer\Shimmer3-9D95_Juliana_Der.bin', 'r');
% fileID = fopen('Juliana\Shimmer\Shimmer3-9D95_Juliana_Der2.bin', 'r');
% fileID = fopen('Juliana\Shimmer\Shimmer3-9D95_Juliana_izq.bin', 'r');
% fileID = fopen('Juliana\Shimmer\Shimmer3-9D95_Juliana_izq2.bin', 'r');

%Fernando
% fileID = fopen('Fernando\Shimmer\Shimmer3-9D95_Fer_der.bin', 'r');
% fileID = fopen('Fernando\Shimmer\Shimmer3-9D95_Fer_der2.bin', 'r');
% fileID = fopen('Fernando\Shimmer\Shimmer3-9D95_Fer_izq.bin', 'r');
% fileID = fopen('Fernando\Shimmer\Shimmer3-9D95_Fer_izq2.bin', 'r');

%Ana
% fileID = fopen('Ana\Shimmer\Shimmer3-9D95_Ana_der.bin', 'r');
% fileID = fopen('Ana\Shimmer\Shimmer3-9D95_Ana_der2.bin', 'r');
% fileID = fopen('Ana\Shimmer\Shimmer3-9D95_Ana_izq.bin', 'r');
% fileID = fopen('Ana\Shimmer\Shimmer3-9D95_Ana_izq2.bin', 'r');

%Juan
% fileID = fopen('Juan\Shimmer\Shimmer3-9D95_Juan_Der.bin', 'r');
% fileID = fopen('Juan\Shimmer\Shimmer3-9D95_Juan_Der2.bin', 'r');
% fileID = fopen('Juan\Shimmer\Shimmer3-9D95_Juan_izq.bin', 'r');
fileID = fopen('Juan\Shimmer\Shimmer3-9D95_Juan_izq2.bin', 'r');

% fileID = fopen('Juan\Shimmer\Shimmer3-9D95_JUAN2_DER.bin', 'r');
% fileID = fopen('Juan\Shimmer\Shimmer3-9D95_JUAN2_DER2.bin', 'r');

% fileID = fopen('Shimmer3-9D95_DANIEL.bin', 'r');


% Verificar si el archivo se abrió correctamente
if fileID == -1
    error('No se pudo abrir el archivo.');
end

% Leer todos los datos como números de tipo double
data = fread(fileID, 'double');

% Cerrar el archivo
fclose(fileID);

% Obtener la longitud del vector de datos
n = length(data);

% Inicializar los vectores
vector1 = []; % Primer vector
vector2 = []; % Segundo vector
vector3 = []; % Tercer vector
vector4 = []; % Cuarto vector

% Asignar los elementos a cada vector según el patrón
for i = 1:4:n
    if i <= n
        vector1 = [vector1; data(i)];
    end
    if i+1 <= n
        vector2 = [vector2; data(i+1)];
    end
    if i+2 <= n
        vector3 = [vector3; data(i+2)];
    end
    if i+3 <= n
        vector4 = [vector4; data(i+3)];
    end
end

fs = 1/mean(diff(vector1));

vector3_multiplicado = vector3 * 1e3;
eda_Shimmer = 1./vector3_multiplicado;
eda_Shimmer = eda_Shimmer * 1000000;
eda_Shimmer_smooth = smoothdata(eda_Shimmer,'rlowess','SmoothingFactor',0.3);

% figure(1)
% plot(eda_Shimmer);
% hold on
% % xlim([eda_Shimmer(1), eda_Shimmer(end)])
% title('Señal EDA Shimmer');
% xlabel('Muestra');
% ylabel('EDA (µS)');


%% Archivo EDA_JDRA
% clear all; close all; clc;
delimiterIn = ',';
headerlinesIn = 0;

%Sebastian
% data = importdata('Sebastian\EDA\Conductancia_Sebas_der_20240918-11_24_18_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebastian\EDA\Conductancia_Sebas_Der2_20240918-11_26_50_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebastian\EDA\Conductancia_Sebas_izq_20240918-11_30_31_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Sebastian\EDA\Conductancia_Sebas_izq2_20240918-11_33_17_AM.txt',delimiterIn,headerlinesIn);

%Marina
% data = importdata('Marina\EDA\Conductancia_Marina_Der_20240918-11_55_15_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Marina\EDA\Conductancia_Marina_Der2_20240918-11_57_39_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Marina\EDA\Conductancia_Marina_izq_20240918-12_00_21_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Marina\EDA\Conductancia_Marina_izq2_20240918-12_03_10_PM.txt',delimiterIn,headerlinesIn);

%Juliana
% data = importdata('Juliana\EDA\Conductancia_Juliana_Der_20240918-12_51_41_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\EDA\Conductancia_Juliana_der2_20240918-12_54_39_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\EDA\Conductancia_Juliana_izq_20240918-12_59_32_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juliana\EDA\Conductancia_Juliana_izq2_20240918-01_01_55_PM.txt',delimiterIn,headerlinesIn);

%Fernando
% data = importdata('Fernando\EDA\Conductancia_Fer_der_20240918-01_23_32_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Fernando\EDA\Conductancia_Fer_der2_20240918-01_25_50_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Fernando\EDA\Conductancia_Fer_izq_20240918-01_17_41_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Fernando\EDA\Conductancia_Fer_izq2_20240918-01_21_06_PM.txt',delimiterIn,headerlinesIn);

%Ana
% data = importdata('Ana\EDA\Conductancia_Ana_der_20240918-01_40_59_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Ana\EDA\Conductancia_Ana_der2_20240918-01_43_56_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Ana\EDA\Conductancia_Ana_izq_20240918-01_47_15_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Ana\EDA\Conductancia_Ana_izq2_20240918-01_49_38_PM.txt',delimiterIn,headerlinesIn);

%Juan
% data = importdata('Juan\EDA\Conductancia_Juan_Der_20240918-05_41_30_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\EDA\Conductancia_Juan_Der2_20240918-05_44_01_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\EDA\Conductancia_Juan_izq_20240918-05_51_04_PM.txt',delimiterIn,headerlinesIn);
data = importdata('Juan\EDA\Conductancia_Juan_izq2_20240918-05_53_23_PM.txt',delimiterIn,headerlinesIn);

% data = importdata('Juan\EDA\Conductancia_JUAN2_DER_20240924-10_41_27_AM.txt',delimiterIn,headerlinesIn);
% data = importdata('Juan\EDA\Conductancia_JUAN2_DER2_20240924-10_44_42_AM.txt',delimiterIn,headerlinesIn);

% data = importdata('Conductancia_JUAN_DER_20240926-01_36_27_PM.txt',delimiterIn,headerlinesIn);

t = data(:,1);
fs = 1/mean(diff(t));
F = round(fs);

% data_eda = data_eda(fs*20:end);
data_eda = data(:,2);
data_eda = data_eda * 1000000;
% data_eda = smoothdata(data_eda,'rlowess','SmoothingFactor',0.02);

t = t - t(1);

% figure(2);
% plot(t, data_eda,'b');
% xlim([t(1),t(end)]);
% title('Señal de EDA - MRU');
% xlabel('Tiempo (segundos)');
% ylabel('EDA (µS)');

%% Interpolación
% x_original = linspace(1, n/4,length(data_eda1));
% x_nuevo = 1:n/4;

x_original = linspace(1, length(data_eda),n/4);
% x_original = linspace(1, length(data_eda));

x_nuevo = 1:length(data_eda);

% Interpolar vector1 al tamaño de vector2
% data_eda1_interpolado = interp1(x_original,data_eda1,x_nuevo,'linear');
eda_Shimmer_interpolado = interp1(x_original,eda_Shimmer,x_nuevo,'linear');

% eda_Shimmer_interpolado = eda_Shimmer_interpolado + 2.5e-06;

% figure(3)
% % plot(eda_Shimmer,'b');
% plot(t,data_eda,'b');
% hold on;
% plot(t,eda_Shimmer_interpolado,'r');
% hold off;
% xlim([t(1),t(end)]);
% title('Señales de EDA');
% xlabel('Tiempo (segundos)');
% ylabel('EDA (µS)');
% legend('MRU','Shimmer');


%% Normalización sobre cero
eda_Shimmer_normalizado = eda_Shimmer_interpolado - mean(eda_Shimmer_interpolado);
data_eda_normalizado = data_eda - mean(data_eda);

figure(4);
subplot(2,1,1);
plot(t,data_eda,'b');
hold on;
plot(t,eda_Shimmer_interpolado,'r');
hold off;
xlim([t(1),t(end)]);
title('Señales de EDA');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('MRU','Shimmer');

subplot(2,1,2);
plot(t,data_eda_normalizado,'b');
hold on;
plot(t,eda_Shimmer_normalizado,'r');
hold off;
xlim([t(1),t(end)]);
title('Señales de EDA normalizadas');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('MRU','Shimmer');

%Valores medios de conductancia
Shimmer_media = mean(abs(eda_Shimmer_normalizado))
MRU_media = mean(abs(data_eda_normalizado))

% Cálculo del MAE (Mean Absolute Error)
% MAE = mean(abs(eda_Shimmer_normalizado - data_eda_normalizado));
MAE = abs(Shimmer_media - MRU_media);

% Cálculo de la desviación estándar de las diferencias
diferencias = mean(eda_Shimmer_normalizado - data_eda_normalizado);
Desviacion = std(diferencias);

% Cálculo del coeficiente de correlación de Pearson
r = corr(eda_Shimmer_normalizado(:), data_eda_normalizado(:));


% % Cálculo de correlación de Spearman
% [rho_SCL, pval] = corr(tonic_component_rescaled_smooth_mru(:), tonic_component_rescaled_smooth_shimmer(:), 'Type', 'Spearman');

% Mostrar resultados
fprintf('MAE: %.4f\n', MAE);
fprintf('Desviación estándar de las diferencias: %.4f\n', Desviacion);
fprintf('Coeficiente de correlación de Pearson: %.4f\n', r);

