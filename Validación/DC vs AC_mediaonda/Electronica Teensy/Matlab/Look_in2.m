clear all; close all; clc;
%% Señal PWM de 490Hz
% Parámetros
f_pwm = 15;                  % Frecuencia de la señal PWM (490 Hz)
amplitud = 3.3;               % Amplitud de la señal PWM (3.3V)
duty_cycle = 50;              % Ciclo de trabajo (50%)
T = 1 / f_pwm;                % Periodo de la señal PWM
fss = 10 * f_pwm;              % Frecuencia de muestreo (4900 Hz)
tt = 1:1/fss:16;              % Vector de tiempo (0.02 segundos para un ciclo completo)

% Generar la señal PWM utilizando operaciones vectorizadas
num_samples = length(tt);
pwm_signal = zeros(1, num_samples); % Inicializar el vector de señal PWM

% Duraciones de los estados alto y bajo
high_duration = T * (duty_cycle / 100);
low_duration = T * (1 - (duty_cycle / 100));

% Crear un ciclo de PWM
for cycle = 0:floor(num_samples * fss / (T * fss)) - 1
    start_idx = cycle * round(T * fss) + 1; % Índice de inicio del ciclo
    end_high_idx = start_idx + round(high_duration * fss) - 1; % Índice final del estado alto
    end_low_idx = start_idx + round(T * fss) - 1; % Índice final del ciclo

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
plot(tt, pwm_signal, 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Amplitude (V)');
title('PWM signal: Frequency 490 Hz and Amplitude: 3.3 V');
grid on;




%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;
% data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
data = importdata('Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',delimiterIn,headerlinesIn);
t = data(:,1);
t = t - t(1);
fs = 1/mean(diff(t));
F = round(fs);
t = t(1:3960);
ac = data(:,2);
res_ac = data(:,2);
res_ac = res_ac(1:3960);
res_dc = data(:,3);
res_dc = res_dc(1:3960);
freq = data(:,4);
freq = freq(1:3960);


figure;
subplot(2,1,1);
plot(t,res_ac,'b');
xlim([0, max(t)])
title('Impedance');
xlabel('Time (s)');
ylabel('Impedance');
subplot(2,1,2);
plot(t,res_dc,'b');
xlim([0, max(t)])
title('Resistance');
xlabel('Time (s)');
ylabel('Resistance');

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_ac_conv = (res_ac*V_ali)/1023;
res_dc_conv = (res_dc*V_ali)/1023;

%% Valor de resistencia de la piel
RO = 3000000;
Ga = 2;

Rskin1 = (res_ac_conv(:,1) * RO) ./ ((V_ali * Ga) - res_ac_conv(:,1));
Rskin2 = (res_dc_conv(:,1) * RO) ./ ((V_ali * Ga) - res_dc_conv(:,1));
%Admitancia
Cskin1 = 1 ./ Rskin1(:,1);

figure;
plot(t,Cskin1,'b');
xlim([0, max(t)])
title('Admittance');

t2 = t(fs*1:fs*16);

% eda_signal = Cskin1(fs*1:fs*19);
eda_signal = 1 ./ Rskin1(fs*1:fs*16);
figure;
plot(t2,eda_signal,'b');
% xlim([0, max(t)])
title('Admittance');

%% Interpolación
len_pwm = length(pwm_signal);
len_eda = length(eda_signal);
% Ejes originales
x1 = linspace(1, len_pwm, len_pwm); % Eje para pwm
x2 = linspace(1, len_eda, len_eda); % Eje para eda
% Determinar el nuevo eje para la interpolación
% new_length = max(len_pwm, len_eda);
xq = linspace(1, len_pwm, len_eda); % Nuevo eje
pwm_interp = interp1(x1, pwm_signal, xq, 'linear', 'extrap'); % Interpolar pwm
% eda_interp = interp1(x2, eda_signal, xq, 'pchip', 'extrap'); % Interpolar eda

% figure;
% plot(t2,pwm_interp);
% hold on;


% Señal de referencia senoidal en fase con la señal PWM
ref_sin = sin(2 * pi * f_pwm * t2); % En fase
ref_cos = cos(2 * pi * f_pwm * t2); % En cuadratura (90° desfase)

figure;
plot(t2, ref_cos, 'LineWidth', 1.5);

% Multiplicación de la señal de EDA con las señales de referencia
mixed_in_phase = eda_signal .* ref_sin;
mixed_in_quadrature = eda_signal .* ref_cos;

% Parámetros del filtro
fc = 5; % Frecuencia de corte en Hz, lo suficientemente baja para captar solo la señal de interés
[b, a] = butter(2, fc / (fs / 2)); % Filtro Butterworth de segundo orden

% Filtrar las señales mezcladas
in_phase_filtered = filtfilt(b, a, mixed_in_phase);
quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);

% Magnitud y ángulo de fase
magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
phase_angle = atan2(quadrature_filtered, in_phase_filtered);
phase_angle = rad2deg(phase_angle);


magnitude = (filtro_movil(magnitude, 400))';
phase_angle = (filtro_movil(phase_angle, 400))';


% Graficar la señal EDA y la señal de referencia PWM
figure;
subplot(4,1,1);
plot(t2, eda_signal);
title('Señal de EDA con Ruido');
xlabel('Tiempo (s)');
ylabel('Amplitud');

subplot(4,1,2);
plot(tt, pwm_signal);
title('Señal PWM de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');

% Graficar la magnitud de la señal detectada
subplot(4,1,3);
plot(t2, magnitude);
title('Magnitud de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Magnitud');

% Graficar el ángulo de fase
subplot(4,1,4);
plot(t2, abs(phase_angle));
title('Ángulo de Fase de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Ángulo de Fase (grados)');


%% Filtro de media móvil
function yout = filtro_movil(y, vent)
    yout = zeros(1, length(y)); % Inicializar salida
    temp_vent = vent; % Ventana temporal

    for i = 1:length(y)
        if i > length(y) - vent
            temp_vent = length(y) - i + 1; % Ajustar ventana al final
        end

        % Calcular la media de los elementos dentro de la ventana
        yout(i) = sum(y(i:i + temp_vent - 1)) / length(y(i:i + temp_vent - 1));
    end
end