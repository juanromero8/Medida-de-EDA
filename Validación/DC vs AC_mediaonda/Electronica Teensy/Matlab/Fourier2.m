clear all; close all; clc;
%%
% Parámetros
% f_square = 490;               % Frecuencia de la onda cuadrada (490 Hz)
% amplitud = 3.3;               % Amplitud de la onda cuadrada (3.3V)
% duty_cycle = 50;              % Ciclo de trabajo (50%)
% T = 1 / f_square;             % Periodo de la señal
% fs = 10000;                   % Frecuencia de muestreo (10 kHz, para cubrir hasta 5000 Hz)
% t = 0:1/fs:0.02;              % Vector de tiempo (0.02 segundos)

f_square = 100;               % Frecuencia de la onda cuadrada (490 Hz)
amplitud = 3.3;               % Amplitud de la onda cuadrada (3.3V)
duty_cycle = 50;              % Ciclo de trabajo (50%)
T = 1 / f_square;             % Periodo de la señal
fs = 10000;                   % Frecuencia de muestreo (10 kHz, para cubrir hasta 5000 Hz)
t = 0:1/fs:1;              % Vector de tiempo (0.02 segundos)

% Inicializar el vector de señal cuadrada
num_samples = length(t);      % Número total de muestras
pwm_signal = zeros(1, num_samples); 

% Duraciones de los estados alto y bajo
high_duration = round(T * fs * (duty_cycle / 100));  % Duración en muestras del estado alto
low_duration = round(T * fs * (1 - (duty_cycle / 100))); % Duración en muestras del estado bajo

% Crear la señal cuadrada ideal
current_index = 1; % Inicializar el índice actual

while current_index <= num_samples
    % Asignar el estado alto
    if current_index + high_duration - 1 <= num_samples
        pwm_signal(current_index:current_index + high_duration - 1) = amplitud; % Estado alto
    end
    current_index = current_index + high_duration; % Mover el índice al final del estado alto
    
    % Asignar el estado bajo
    if current_index <= num_samples
        pwm_signal(current_index:current_index + low_duration - 1) = 0; % Estado bajo
    end
    current_index = current_index + low_duration; % Mover el índice al final del estado bajo
end

% Graficar la señal cuadrada generada
figure;
plot(t, pwm_signal, 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude (V)');
title('PWM signal: Frequency 100 Hz and Amplitude: 3.3 V');
grid on;
% axis([0 0.02 -0.5 amplitud + 0.5]); % Ajustar ejes para ver mejor la señal
axis([0 0.1 -0.5 amplitud + 0.5]); % Ajustar ejes para ver mejor la señal

% Calcular y graficar la Transformada de Fourier de la señal
N = length(pwm_signal);     % Tamaño de la señal
f = (0:N-1) * (fs/N);       % Vector de frecuencia
P2 = abs(fft(pwm_signal));   % Magnitudes
P1 = P2(1:N/2+1);           % Mantener solo la mitad positiva
P1(2:end-1) = 2 * P1(2:end-1); % Ajustar la amplitud

% Graficar la Transformada de Fourier
figure;
plot(f(1:N/2+1), P1/N);     % Normalizar la magnitud
xlabel('Frequency (Hz)');
ylabel('Magnitude (V)');
title('PWM signal: Frequency Spectrum');
grid on;
% xlim([-100 5000]); % Ajustar el rango del eje x para que inicie en -10 Hz y termine en 5000 Hz
xlim([-30 1000]); % Ajustar el rango del eje x para que inicie en -10 Hz y termine en 5000 Hz

% Mostrar el valor DC (frecuencia 0)
DC_value = P1(1) / N;       % Esto debería ser aproximadamente la mitad de la amplitud
disp(['Valor DC (frecuencia 0 Hz): ', num2str(DC_value)]);

