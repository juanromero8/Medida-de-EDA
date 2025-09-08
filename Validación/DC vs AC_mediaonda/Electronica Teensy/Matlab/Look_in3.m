clear all; close all; clc;
%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;
data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',delimiterIn,headerlinesIn);
t = data(:,1);
t = t - t(1);
fs = 1/mean(diff(t));
F = round(fs);
tt = t(1:3960);
t = t(1:3960);
ac = data(:,2);
res_ac = data(:,2);
res_ac = res_ac(1:3960);
res_dc = data(:,3);
res_dc = res_dc(1:3960);
frequencies = data(:,4);
frequencies = frequencies(1:3960);

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_ac_conv = (res_ac*V_ali)/1023;
res_dc_conv = (res_dc*V_ali)/1023;

% Valor de resistencia de la piel
RO = 3000000;
Ga = 2;

Rskin1 = (res_ac_conv(:,1) * RO) ./ ((V_ali * Ga) - res_ac_conv(:,1));
Rskin2 = (res_dc_conv(:,1) * RO) ./ ((V_ali * Ga) - res_dc_conv(:,1));
%Admitancia
Cskin1 = 1 ./ Rskin1(:,1);

% figure;
% plot(t,Cskin1,'b');
% xlim([0, max(t)])
% title('Admittance');

% t2 = t(fs*1:fs*16);

% eda_signal = Cskin1(fs*1:fs*19);
% eda_signal = Rskin1;
eda_signal = Cskin1;
figure(1);
plot(t,eda_signal,'b');
% xlim([0, max(t)])
title('Impedance');
xlabel('Time (s)');
ylabel('Impedance (Ω)');

%% Señales de referencia
% Parámetros
% frequencies = [15, 20, 30, 40, 50, 60, 70, 80, 90, 100]; % Vector de frecuencias (en Hz)
fs = 1000; % Frecuencia de muestreo (20 Hz)
total_time = 200; % Duración total en segundos
t = 0:1/fs:total_time; % Vector de tiempo de 0 a total_time

% Inicializar las señales de referencia
ref_sin = zeros(size(t));
ref_cos = zeros(size(t));

% Duración de cada frecuencia (20 segundos)
change_duration = total_time / length(frequencies);

% Recorrer el tiempo y generar las señales
for i = 1:length(t)
    % Calcular el índice de frecuencia según el tiempo
    index = floor(t(i) / change_duration) + 1; % Cambiar de frecuencia cada change_duration segundos
    if index > length(frequencies) % Asegurarse de no exceder el tamaño del vector
        index = length(frequencies); % Limitar al último índice
    end

    current_freq = frequencies(index); % Obtener la frecuencia actual

    % Generar las señales seno y coseno
    ref_sin(i) = sin(2 * pi * current_freq * t(i)); % Señal seno
    ref_cos(i) = cos(2 * pi * current_freq * t(i)); % Señal coseno
end

% Graficar las señales de referencia
figure(2);
subplot(2, 1, 1);
plot(t, ref_sin);
title('Señal Seno de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');
grid on;

subplot(2, 1, 2);
plot(t, ref_cos);
title('Señal Coseno de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');
grid on;

% %% Interpolación de la impedancia respecto a las señales seno y coseno
% len_sin = length(ref_sin);
% len_res = length(eda_signal);
% % Ejes originales
% x1 = linspace(1, len_sin, len_sin); 
% x2 = linspace(1, len_res, len_res); 
% 
% % Determinar el nuevo eje para la interpolación
% new_length = max(len_sin, len_res);
% xq = linspace(1, new_length, new_length); % Nuevo eje
% 
% % Interpolación
% sin_interp = interp1(x1, ref_sin, xq, 'linear', 'extrap'); % Interpolar v1
% res_interp = interp1(x2, eda_signal, xq, 'linear', 'extrap'); % Interpolar v2
% 
% figure(3);
% subplot(2, 1, 1);
% plot(t, sin_interp );
% title('Señal Seno de Referencia');
% xlabel('Tiempo (s)');
% ylabel('Amplitud');
% grid on;
% 
% subplot(2, 1, 2);
% plot(t, res_interp);
% title('Impedance');
% xlabel('Tiempo (s)');
% ylabel('Impendance');
% grid on;

%% Interpolación de las señales seno y coseno respecto de la señal de impedancia
len_sin = length(ref_sin);
len_cos = length(ref_cos);
len_eda = length(eda_signal);
% Ejes originales
x1 = linspace(1, len_sin, len_sin); % Eje para sin
x2 = linspace(1, len_eda, len_eda); % Eje para eda
x3 = linspace(1, len_cos, len_cos); % Eje para cos

% Determinar el nuevo eje para la interpolación
% new_length = max(len_pwm, len_eda);
xq = linspace(1, len_sin, len_eda); % Nuevo eje
sin_interp = interp1(x1, ref_sin, xq, 'linear', 'extrap'); % Interpolar sin

xqq = linspace(1, len_cos, len_eda);
cos_interp = interp1(x3, ref_cos, xqq, 'linear', 'extrap'); % Interpolar cos

figure(4);
subplot(3, 1, 1);
plot(tt, sin_interp );
title('Señal Seno de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');
grid on;

subplot(3, 1, 2);
plot(tt, cos_interp);
title('Señal Coseno de Referencia');
xlabel('Tiempo (s)');
ylabel('Amplitud');
grid on;

subplot(3, 1, 3);
plot(tt, eda_signal);
title('Impedance');
xlabel('Tiempo (s)');
ylabel('Impendance');
grid on;

%% Multiplicación de la señal de impedancia con las señales de referencia
% Mezcla de señales de referencia y señal de entrada
mixed_in_phase = eda_signal .* sin_interp;
mixed_in_quadrature = eda_signal .* cos_interp;

% Parámetros del filtro
fc = 5; % Frecuencia de corte en Hz, para la señal de interés
fs = 20; % Frecuencia de muestreo
[b, a] = butter(2, fc / (fs / 2)); % Filtro Butterworth de segundo orden

% Filtrar las señales mezcladas
in_phase_filtered = filtfilt(b, a, mixed_in_phase);
quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);

% Cálculo de la magnitud y ángulo de fase
magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
phase_angle = atan2(quadrature_filtered, in_phase_filtered); % Fase en radianes
phase_angle = rad2deg(phase_angle); % Convertir a grados

magnitude = (filtro_movil(magnitude, 400))';
phase_angle = (filtro_movil(phase_angle, 400))';

% Verificación y visualización
figure(5);
subplot(3,1,1);
plot(tt,eda_signal);
title('Señal EDA Original');
xlabel('Tiempo (s)');
ylabel('Amplitud');

subplot(3,1,2);
plot(tt,in_phase_filtered);
hold on;
plot(quadrature_filtered);
title('Señales Filtradas: In Phase y Quadrature');
xlabel('Tiempo (s)');
ylabel('Amplitud');
legend('In Phase', 'Quadrature');

subplot(3,1,3);
plot(tt,phase_angle);
title('Ángulo de Fase (°)');
xlabel('Tiempo (s)');
ylabel('Ángulo de Fase (°)');




% figure(5);
% subplot(3,1,1);
% plot(tt, eda_signal);
% title('Señal de EDA con Ruido');
% xlabel('Tiempo (s)');
% ylabel('Amplitud');
% 
% % Graficar la magnitud de la señal detectada
% subplot(3,1,2);
% plot(tt, magnitude);
% title('Magnitud de la Señal de EDA');
% xlabel('Tiempo (s)');
% ylabel('Magnitud');
% 
% % Graficar el ángulo de fase
% subplot(3,1,3);
% plot(tt, abs(phase_angle));
% title('Ángulo de Fase de la Señal de EDA');
% xlabel('Tiempo (s)');
% ylabel('Ángulo de Fase (grados)');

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