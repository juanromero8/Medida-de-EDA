clear all; close all; clc;
DC_AC;
%% Señal AC
% t_a = data_ac(:,1); % Tiempo
t_a = t - t(1);
fs_a = 1 / mean(diff(t_a));
F_ac = round(fs_a);

% data_eda1 = eda_dc2 * 1000000;
% data_eda1 = eda_ac1;
eda_ac = eda_ac1;

%Aplicación Lock-in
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

% Igualar tamaño de vectores
eda_repeated = repmat(eda_ac, 1, ceil(length(ref_sin) / length(eda_ac)));
eda_repeated = eda_repeated(1:length(ref_sin));

% Multiplicación de la señal de EDA con las señales de referencia
mixed_in_phase = eda_repeated .* ref_sin;
mixed_in_quadrature = eda_repeated .* ref_cos;

% Filtro Butterworth para extraer señal de interés
fc = 5; % Frecuencia de corte en Hz
[b, a] = butter(1, fc / (fss / 2));
in_phase_filtered = filtfilt(b, a, mixed_in_phase);
quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);

% Cálculo de magnitud y ángulo de fase
magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
phase_angle = atan2(quadrature_filtered, in_phase_filtered);
phase_angle = rad2deg(phase_angle);
 
% Ajuste de longitud
magnitude_ac = magnitude(1:length(t_a));
phase_angle_ac = abs(phase_angle(1:length(t_a)));

% Cálculo de conductancia y susceptancia
angle = min(phase_angle_ac);
G_ac = eda_ac .* cos(min(phase_angle_ac) * pi / 180);
B_ac = eda_ac .* sin(min(phase_angle_ac) * pi / 180);

figure('Name', 'Conductance and Susceptance')
subplot(211);
plot(t_a, G_ac);
xlim([0 t_a(end)])
title('Conductance');
xlabel('Time (s)');
ylabel('EDA (uS)');
subplot(212);
plot(t_a, B_ac);
xlim([0 t_a(end)])
title('Susceptance');
xlabel('Time (s)');
ylabel('EDA (uS)');