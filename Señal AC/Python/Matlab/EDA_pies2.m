clear all; close all; clc;

%% Procesamiento de los datos
% [data_dxo, t1, C_sensores_dxo, eda_filtrada_dxo] = process_data('device_1_20250131_111222.txt', 'Pie Derecho');
% [data_izq, t2, C_sensores_izq, eda_filtrada_izq] = process_data('device_2_20250131_111222.txt', 'Pie Izquierdo');

% [data_dxo, t1, C_sensores_dxo, eda_filtrada_dxo] = process_data('device_1_20250131_110412.txt', 'Pie Derecho');
% [data_izq, t2, C_sensores_izq, eda_filtrada_izq] = process_data('device_2_20250131_110412.txt', 'Pie Izquierdo');
% 
% [data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('device_1_20250131_110028.txt', 'Pie Derecho');
% [data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('device_2_20250131_110028.txt', 'Pie Izquierdo');
% 
% [data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('device_1_20250227_155032.txt', 'Pie Derecho');
% [data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('device_2_20250227_155032.txt', 'Pie Izquierdo');

%Prueba 25/02/2025
% %Plantillas originales
% [data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('Prueba_25_02_2025\device_2_20250225_112423.txt', 'Pie Derecho');
% [data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('Prueba_25_02_2025\device_1_20250225_112423.txt', 'Pie Izquierdo');

%Plantillas con cartulina
% [data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('Prueba_25_02_2025\device_2_20250225_113116_cartulina.txt', 'Pie Derecho');
% [data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('Prueba_25_02_2025\device_1_20250225_113116_cartulina.txt', 'Pie Izquierdo');

%Plantillas con tela pie derecho
% [data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('Prueba_25_02_2025\device_2_20250225_113450_tela.txt', 'Pie Derecho');
% [data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('Prueba_25_02_2025\device_1_20250225_113450_tela.txt', 'Pie Izquierdo');


% disp('Datos cargados en el workspace:');
% whos;

% Cargar y procesar datos de los archivos
[data_dxo, t1, fs1, C_sensores_dxo, eda_filtrada_dxo] = process_data('Daniel\DC_Signal_20250410_152315_20Hz.txt', 'DC excitation');
[data_izq, t2, fs2, C_sensores_izq, eda_filtrada_izq] = process_data('Daniel\AC_Signal_20250410_152315_20Hz.txt', 'AC excitation');

function [data, t, fs, C_sensores, eda_filtrada] = process_data(filename, pie_label)
    delimiterIn = ','; 
    headerlinesIn = 0;

    % 📌 Intentar cargar los datos
    try
        data = importdata(filename, delimiterIn, headerlinesIn);
    catch
        error('❌ Error: No se pudo abrir el archivo %s', filename);
    end

    % 📌 Extracción de columnas
    t = data(:, 1); % Tiempo
    sensores = data(:, 2:end); % Sensores (Hallux, Antepie, Mediopie, Talón)
    
    % 📌 Normalización del tiempo
    t = t - t(1);
    fs = 1 / mean(diff(t)); % Frecuencia de muestreo estimada

    % 📌 Parámetros del sistema
    V_ali = 3.3; % Voltaje de alimentación
    RO = 3e6;    % 3 MΩ resistencia de referencia
    Ga = 2;      % Ganancia del sistema

    % 📌 Conversión ADC → Voltaje → Resistencia → Conductancia
    V_sensores = (sensores * V_ali) / 4095; % Convertir a voltaje
    R_sensores = (V_sensores .* RO) ./ ((V_ali * Ga) - V_sensores); % Resistencia
    C_sensores = 1 ./ R_sensores; % Conductancia

    % 📌 Filtrado con media móvil o suavizado
    ventana = 20;
    eda_filtrada = smoothdata(C_sensores, 'movmean', ventana);

    % 📌 Gráficas
    nombres_sensores = {'Hallux', 'Antepie', 'Mediopie', 'Talón'};
    figure('Name', pie_label);
    
    for i = 1:4
        subplot(2, 2, i);
        plot(t, C_sensores(:, i), 'b', 'LineWidth', 1);
        hold on;
        plot(t, eda_filtrada(:, i), 'r', 'LineWidth', 1);
        hold off;
        xlabel('Tiempo (s)');
        ylabel('Siemens (S)');
        legend('Original', 'Filtrado');
        title(nombres_sensores{i});
    end
    
    % 📌 Título global con formato seguro
    sgtitle(sprintf('Medida de EDA en el %s', pie_label));
end


