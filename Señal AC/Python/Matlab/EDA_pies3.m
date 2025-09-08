clear all; close all; clc;

%Parámetros generales
V_ali = 3.3; % Voltaje de alimentación
Ga = 2;      % Ganancia del sistema
ventana_filtro = 200; % Ventana de filtrado

%Cargar y procesar datos
[data_dc, t_d, fs_dc, Con_dc, eda_dc] = process_signal('Juan\DC_Signal_20250409_182746_20Hz.txt', 3e6, V_ali, Ga, ventana_filtro);
[data_ac, t_a, fs_ac, Con_ac, eda_ac] = process_signal('Juan\AC_Signal_20250409_182746_20Hz.txt', 1e6, V_ali, Ga, ventana_filtro);

%Gráficas
figure('Name', 'DC and AC excitation for EDA measurement');

subplot(2,1,1);
plot(t_d, Con_dc, 'b', 'LineWidth', 1);
hold on;
plot(t_d, eda_dc, 'r', 'LineWidth', 1);
hold off;
xlabel('Time (s)');
ylabel('Siemens (S)');
legend('Raw', 'Filtered');
title('DC Excitation');

subplot(2,1,2);
plot(t_a, Con_ac, 'b', 'LineWidth', 1);
hold on;
plot(t_a, eda_ac, 'r', 'LineWidth', 1);
hold off;
xlabel('Tiempo (s)');
ylabel('Siemens (S)');
legend('Raw', 'Filtered');
title('AC Excitation');

%Función para procesar la señal
function [data, t, fs, Con, eda] = process_signal(filename, RO, V_ali, Ga, ventana_filtro)
    delimiterIn = ',';
    headerlinesIn = 0;

    % Cargar datos
    try
        data = importdata(filename, delimiterIn, headerlinesIn);
    catch
        error('Error: No se pudo abrir el archivo %s', filename);
    end

    % Extraer columnas
    t = data(:,1); % Tiempo
    res = (data(:,2) * V_ali) / 4095; % Conversión digital a voltaje

    % Normalizar tiempo y calcular frecuencia de muestreo
    t = t - t(1);
    fs = 1 / mean(diff(t));

    % Conversión a resistencia y conductancia
    R = (res * RO) ./ ((V_ali * Ga) - res);
    Con = 1 ./ R;

    % Filtrado con media móvil
    eda = smoothdata(Con, 'movmean', ventana_filtro);
end





