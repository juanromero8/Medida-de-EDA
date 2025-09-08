clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

%Parámetros generales
V_ali = 3.3; % Voltaje de alimentación
Ga = 2;      % Ganancia del sistema
ventana_filtro = 20; % Ventana de filtrado

%Cargar y procesar datos
% [data_dc, t_d, fs_dc, Con_dc, eda_dc] = process_signal('DC_Signal_20250304_171048.txt', 3e6, V_ali, Ga, 20);
% [data_ac, t_a, fs_ac, Con_ac, eda_ac] = process_signal('AC_Signal_20250304_171048.txt', 1e6, V_ali, Ga, ventana_filtro);

[data_dc, t_d, fs_dc, Con_dc, eda_dc] = process_signal('DC_Signal_20250305_171847.txt', 3e6, V_ali, Ga, 20);
[data_ac, t_a, fs_ac, Con_ac, eda_ac] = process_signal('AC_Signal_20250305_171847.txt', 1e6, V_ali, Ga, ventana_filtro);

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
%%

% APLICACIÓN DEL MÉTODO DE AMPLIFICACIÓN LOCK-IN
freq = 20; %Frecuencia de la señal de excitación

%Señales de referencia
fss = 10 * freq;
tt = 0:1/fss:t_a(end);
% tt = 0:1/fs_ac:t_a(end);
ref_sin = sin(2 * pi * freq * tt);
ref_cos = cos(2 * pi * freq * tt);

% figure('Name', 'Reference Signals')
% subplot(211);
% plot(tt, ref_sin);
% title('Sin reference');
% subplot(212);
% plot(tt, ref_cos);
% title('Cos reference');


%% Igualar tamaño de vectores
eda_repeated = repmat(eda_ac, 1, ceil(length(ref_sin) / length(eda_ac)));
eda_repeated = eda_repeated(1:length(ref_sin));

% % figure('Name', 'AC result')
% % plot(tt, eda_repeated);

% Multiplicación de la señal de EDA con las señales de referencia
mixed_in_phase = eda_repeated .* ref_sin;
mixed_in_quadrature = eda_repeated .* ref_cos;
 
% Filtro Butterworth para extraer señal de interés
fc = 5; % Frecuencia de corte en Hz
[b, a] = butter(1, fc / (fss / 2));
in_phase_filtered = filtfilt(b, a, mixed_in_phase);
quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);
% 
% % Cálculo de magnitud y ángulo de fase
magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
phase_angle = atan2(quadrature_filtered, in_phase_filtered);
phase_angle = rad2deg(phase_angle);
% 
% Ajuste de longitud
magnitude_ac = magnitude(1:length(t_a));
phase_angle_ac = abs(phase_angle(1:length(t_a)));

figure('Name', 'Magnitude and Phase angle')
subplot(211);
plot(t_a, magnitude_ac);
title('Magnitude');
subplot(212);
plot(t_a, phase_angle_ac);
title('Phase angle');

% Cálculo de conductancia y susceptancia
G_ac = eda_ac .* cos(min(phase_angle_ac) * pi / 180);
B_ac = eda_ac .* sin(min(phase_angle_ac) * pi / 180);

figure('Name', 'Conductance and Susceptance')
subplot(211);
plot(t_a, G_ac);
title('Conductance');
subplot(212);
plot(t_a, B_ac);
title('Susceptance');



%% Función para procesar la señal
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









