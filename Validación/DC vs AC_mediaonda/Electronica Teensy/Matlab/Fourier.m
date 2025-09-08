clear all; close all; clc;
%% Señal PWM de 490Hz
% Parámetros
f_pwm = 490;                  % Frecuencia de la señal PWM (490 Hz)
% f_pwm = 100;                  % Frecuencia de la señal PWM (490 Hz)
amplitud = 3.3;               % Amplitud de la señal PWM (3.3V)
duty_cycle = 50;              % Ciclo de trabajo (50%)
T = 1 / f_pwm;                % Periodo de la señal PWM
fs = 10 * f_pwm;              % Frecuencia de muestreo (4900 Hz)
t = 0:1/fs:0.02;              % Vector de tiempo (0.02 segundos para un ciclo completo)
% t = 0:1/fs:0.1;              % Vector de tiempo (0.02 segundos para un ciclo completo)

% Generar la señal PWM utilizando operaciones vectorizadas
num_samples = length(t);
pwm_signal = zeros(1, num_samples); % Inicializar el vector de señal PWM

% Duraciones de los estados alto y bajo
high_duration = T * (duty_cycle / 100);
low_duration = T * (1 - (duty_cycle / 100));

% Crear un ciclo de PWM
for cycle = 0:floor(num_samples * fs / (T * fs)) - 1
    start_idx = cycle * round(T * fs) + 1; % Índice de inicio del ciclo
    end_high_idx = start_idx + round(high_duration * fs) - 1; % Índice final del estado alto
    end_low_idx = start_idx + round(T * fs) - 1; % Índice final del ciclo

    % Asignar el valor de la señal PWM
    if end_high_idx <= num_samples
        pwm_signal(start_idx:end_high_idx) = amplitud; % Estado alto
    end
    if end_low_idx <= num_samples
        pwm_signal(end_high_idx + 1:end_low_idx) = 0; % Estado bajo
    end
end

% Graficar la señal PWM generada
figure;
plot(t, pwm_signal, 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude (V)');
title('PWM signal: Frequency 490 Hz and Amplitude: 3.3 V');
grid on;

% Calcular y graficar la Transformada de Fourier de la señal PWM
N = length(pwm_signal); % Tamaño de la señal
f = (0:N-1) * (fs/N); % Vector de frecuencia
P2 = abs(fft(pwm_signal)); % Magnitudes
P1 = P2(1:N/2+1); % Mantener solo la mitad positiva
P1(2:end-1) = 2 * P1(2:end-1); % Ajustar la amplitud

% Graficar la Transformada de Fourier
figure;
plot(f(1:N/2+1), P1/N);
xlabel('Frequency (Hz)');
ylabel('Magnitude (V)');
title('PWM signal: Frequency Spectrum');
grid on;
xlim([-100 max(f(1:N/2+1))]); % Ajustar el rango del eje x para que inicie en -10 Hz

% Mostrar el valor DC (frecuencia 0)
DC_value = P1(1)/N; % Esto debería ser aproximadamente 1.65V
disp(['Valor DC (frecuencia 0 Hz): ', num2str(DC_value)]);

