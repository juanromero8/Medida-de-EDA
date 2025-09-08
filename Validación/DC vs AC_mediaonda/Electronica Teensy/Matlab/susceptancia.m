clear all; close all; clc;
% Parámetros de la señal EDA medida
DC_AC;
%%
% Parámetros de la señal EDA medida
fs = 1000;  % Frecuencia de muestreo (ajustar según tu caso)
eda_signal_ac = eda_dc1;  % Señal de EDA medida con excitación en AC

% Transformada de Hilbert para separar la parte real e imaginaria
analytic_signal = hilbert(eda_signal_ac);  % Transformada de Hilbert
conductance_signal = real(analytic_signal);  % Parte real (Conductancia)
susceptance_signal = imag(analytic_signal);  % Parte imaginaria (Susceptancia)

% Ajuste de magnitud para la susceptancia (si es necesario)
scaling_factor = 1;  % Ajuste este factor si es necesario
susceptance_signal_scaled = scaling_factor * susceptance_signal;

% Graficar los resultados
t = (0:length(eda_signal_ac)-1) / fs;  % Vector de tiempo

figure;
subplot(3,1,1);
plot(t, eda_signal_ac, 'b', 'LineWidth', 1.5);
xlabel('Tiempo (s)');
ylabel('Señal EDA');
title('Señal EDA medida con excitación en AC');

subplot(3,1,2);
plot(t, conductance_signal, 'g', 'LineWidth', 1.5);
xlabel('Tiempo (s)');
ylabel('Conductancia');
title('Componente de Conductancia (Parte Real de la Transformada de Hilbert)');

subplot(3,1,3);
plot(t, susceptance_signal_scaled, 'r', 'LineWidth', 1.5);
xlabel('Tiempo (s)');
ylabel('Susceptancia');
title('Componente de Susceptancia (Parte Imaginaria de la Transformada de Hilbert)');

