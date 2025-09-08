clear all; close all; clc;
%% Leer datos de resistencia
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq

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
% 
% 
% figure(1);
% subplot(2,1,1);
% plot(t,res_ac,'b');
% xlim([0, max(t)])
% title('Impedance');
% xlabel('Time (s)');
% ylabel('Impedance');
% subplot(2,1,2);
% plot(t,res_dc,'b');
% xlim([0, max(t)])
% title('Resistance');
% xlabel('Time (s)');
% ylabel('Resistance');

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_ac_conv = (res_ac*V_ali)/1023;
res_dc_conv = (res_dc*V_ali)/1023;

%% Filtro media móvil y valor de resistencia de la piel
vent = 400;
res_ac_filtro = (filtro_movil(res_ac_conv, 400))';
res_dc_filtro = (filtro_movil(res_dc_conv, 20))';

% Valor resistencia de la piel
RO = 3000000;
Ga = 2;

Rskin1 = (res_ac_filtro(:,1) * RO) ./ ((V_ali * Ga) - res_ac_filtro(:,1));
Rskin2 = (res_dc_filtro(:,1) * RO) ./ ((V_ali * Ga) - res_dc_filtro(:,1));

Rskin11 = smoothdata(Rskin1,'sgolay','SmoothingFactor',1);
Rskin22 = smoothdata(Rskin2,'sgolay','SmoothingFactor',0.3);

% res_ac_filtro2 = (filtro_movil(Rskin1, 400))';

Rskin11 = Rskin1;
% Rskin22 = Rskin2;

figure(2);
subplot(2,1,1);
plot(t,Rskin11,'b');
xlim([0, max(t)])
title('Impedance');
xlabel('Time (s)');
ylabel('Impedance (Ω)');
subplot(2,1,2);
plot(t,Rskin22,'b');
xlim([0, max(t)])
title('Resistance');
xlabel('Time (s)');
ylabel('Resistance (Ω)');


%Admitancia
Cskin1 = 1 ./ Rskin11(:,1);
Cskin1_mean = sum(Cskin1(:,1)) / length(Cskin1);

fs = 1000; % Frecuencia de muestreo en Hz
f_pwm = 100; % Frecuencia de la señal PWM
duty_cycle = 50; % Ciclo de trabajo del PWM en porcentaje
duration = 200;
t2 = 0:1/fs:duration; % Tiempo de 1 segundo

% Señal PWM de referencia
ref_pwm = square(2 * pi * f_pwm * t2, duty_cycle);

% Señal de EDA medida (simulada con ruido)
signal_amplitude = 1;
% eda_signal = signal_amplitude * sin(2 * pi * f_pwm * t) + 0.3 * randn(size(t)); 
eda_signal = Cskin1;

% Señal de referencia senoidal en fase con la señal PWM
ref_sin = sin(2 * pi * f_pwm * t2); % En fase
ref_cos = cos(2 * pi * f_pwm * t2); % En cuadratura (90° desfase)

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

% Graficar la señal EDA y la señal de referencia PWM
subplot(4,1,1);
plot(t, eda_signal);
title('Señal de EDA con Ruido');
xlabel('Tiempo (s)');
ylabel('Amplitud');

subplot(4,1,2);
plot(t, ref_pwm);
title('Señal PWM de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');

% Graficar la magnitud de la señal detectada
subplot(4,1,3);
plot(t, magnitude);
title('Magnitud de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Magnitud');

% Graficar el ángulo de fase
subplot(4,1,4);
plot(t, phase_angle);
title('Ángulo de Fase de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Ángulo de Fase (radianes)');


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