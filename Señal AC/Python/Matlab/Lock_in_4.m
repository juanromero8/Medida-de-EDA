clear all; close all; clc;
%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

%% Juan
% data_dc = importdata('Juan\DC_Signal_20250410_104652_5Hz_2.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Juan\AC_Signal_20250410_104652_5Hz_2.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;

% data_dc = importdata('Juan\DC_Signal_20250410_105410_10Hz_2.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Juan\AC_Signal_20250410_105410_10Hz_2.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;

% data_dc = importdata('Juan\DC_Signal_20250410_103631_20Hz_2.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Juan\AC_Signal_20250410_103631_20Hz_2.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;

% data_dc = importdata('Juan\DC_Signal_20250409_185513_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('Juan\AC_Signal_20250409_185513_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% Sebas
% data_dc = importdata('Sebas\DC_Signal_20250410_111322_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Sebas\AC_Signal_20250410_111322_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;

% data_dc = importdata('Pruebas\DC_Signal_20250307_113248_2Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Pruebas\AC_Signal_20250307_113248_2Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 20;
% angle = 1.4;

% data_dc = importdata('Sebas\DC_Signal_20250410_111814_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Sebas\AC_Signal_20250410_111814_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;

% data_dc = importdata('Sebas\DC_Signal_20250410_112225_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Sebas\AC_Signal_20250410_112225_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;

% data_dc = importdata('Sebas\DC_Signal_20250410_112617_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('Sebas\AC_Signal_20250410_112617_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% Leonardo
% data_dc = importdata('Leonardo\DC_Signal_20250410_113456_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Leonardo\AC_Signal_20250410_113456_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;

% data_dc = importdata('Leonardo\DC_Signal_20250410_113840_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Leonardo\AC_Signal_20250410_113840_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;
 
% data_dc = importdata('Leonardo\DC_Signal_20250410_114222_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Leonardo\AC_Signal_20250410_114222_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;

% data_dc = importdata('Leonardo\DC_Signal_20250410_114610_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('Leonardo\AC_Signal_20250410_114610_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% Marta
% data_dc = importdata('Marta\DC_Signal_20250410_124553_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Marta\AC_Signal_20250410_124553_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;
 
% data_dc = importdata('Marta\DC_Signal_20250410_124936_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Marta\AC_Signal_20250410_124936_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;
  
% data_dc = importdata('Marta\DC_Signal_20250410_125312_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Marta\AC_Signal_20250410_125312_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;
 
% data_dc = importdata('Marta\DC_Signal_20250410_125656_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('Marta\AC_Signal_20250410_125656_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% María
% data_dc = importdata('María\DC_Signal_20250410_132400_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('María\AC_Signal_20250410_132400_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;
 
% data_dc = importdata('María\DC_Signal_20250410_132800_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('María\AC_Signal_20250410_132800_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;
  
% data_dc = importdata('María\DC_Signal_20250410_133211_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('María\AC_Signal_20250410_133211_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;
 
% data_dc = importdata('María\DC_Signal_20250410_133556_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('María\AC_Signal_20250410_133556_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% Sergio
% data_dc = importdata('Sergio\DC_Signal_20250410_135214_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Sergio\AC_Signal_20250410_135214_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;
 
% data_dc = importdata('Sergio\DC_Signal_20250410_135557_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Sergio\AC_Signal_20250410_135557_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;

% data_dc = importdata('Sergio\DC_Signal_20250410_135937_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Sergio\AC_Signal_20250410_135937_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;

%% Juliana
% data_dc = importdata('Juliana\DC_Signal_20250410_140944_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Juliana\AC_Signal_20250410_140944_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;
 
% data_dc = importdata('Juliana\DC_Signal_20250410_141846_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Juliana\AC_Signal_20250410_141846_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;
  
% data_dc = importdata('Juliana\DC_Signal_20250410_142335_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Juliana\AC_Signal_20250410_142335_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;

%% Daniel
% data_dc = importdata('Daniel\DC_Signal_20250410_151439_5Hz.txt', delimiterIn, headerlinesIn); % 5Hz
% data_ac = importdata('Daniel\AC_Signal_20250410_151439_5Hz.txt', delimiterIn, headerlinesIn);
% freq = 5; %Frecuencia de la señal de excitación
% fil_ac = 40;
% angle = 1.4;
 
% data_dc = importdata('Daniel\DC_Signal_20250410_151818_10Hz.txt', delimiterIn, headerlinesIn); % 10Hz
% data_ac = importdata('Daniel\AC_Signal_20250410_151818_10Hz.txt', delimiterIn, headerlinesIn);
% freq = 10; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 4.9;
  
% data_dc = importdata('Daniel\DC_Signal_20250410_152315_20Hz.txt', delimiterIn, headerlinesIn); % 20Hz
% data_ac = importdata('Daniel\AC_Signal_20250410_152315_20Hz.txt', delimiterIn, headerlinesIn);
% freq = 20; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 7;
 
% data_dc = importdata('Daniel\DC_Signal_20250410_152851_100Hz.txt', delimiterIn, headerlinesIn); % 100Hz
% data_ac = importdata('Daniel\AC_Signal_20250410_152851_100Hz.txt', delimiterIn, headerlinesIn);
% freq = 100; %Frecuencia de la señal de excitación
% fil_ac = 500;
% angle = 15;

%% Parámetros generales
V_ali = 3.3; % Voltaje de alimentación
Ga = 2;      % Ganancia del sistema
ventana_filtro = 20; % Ventana de filtrado
% freq = 20; %Frecuencia de la señal de excitación

%% Señal DC
t_d = data_dc(:,1); % Tiempo
t_d = t_d - t_d(1);
fs_d = 1 / mean(diff(t_d));
F_dc = round(fs_d);
% t_d = t_d(1:180*fs_d);

res_d = data_dc(:,2);
% res_d = res_d(1:180*fs_d);
res_dc = (res_d * V_ali) / 1023; % Conversión digital a voltaje

% Conversión a resistencia y conductancia
RO_dc = 3e6;
R_dc = (res_dc * RO_dc) ./ ((V_ali * Ga) - res_dc);
Con_dc = 1 ./ R_dc;
Con_dc = Con_dc * 1000000;
eda_dc = smoothdata(Con_dc, 'movmean', ventana_filtro);

% t_d = t_d((50*F_dc):(155*F_dc)); 
% Con_dc = Con_dc ((50*F_dc):(155*F_dc)); 
% eda_dc = eda_dc((50*F_dc):(155*F_dc)); 

%% Señal AC
t_a = data_ac(:,1); % Tiempo
t_a = t_a - t_a(1);
fs_a = 1 / mean(diff(t_a));
F_ac = round(fs_a);
% t_a = t_a(1:180*fs_a);

res_a = data_ac(:,2);
% res_a = res_a(1:180*fs_a);
res_ac = (res_a * V_ali) / 1023; % Conversión digital a voltaje
% res_ac = abs(((res_a * V_ali) / 1023) - (V_ali / 2)); % Conversión digital a voltaje
% res_ac = res_ac * (-1);
% Conversión a resistencia y conductancia
RO_ac = 1e6;
R_ac = (res_ac * RO_ac) ./ ((V_ali * Ga) - res_ac);
Con_ac = 1 ./ R_ac;
Con_ac = Con_ac * 1000000;
% eda_ac = smoothdata(Con_ac, 'movmean', 40);
eda_ac = smoothdata(Con_ac, 'movmean', fil_ac);
eda_ac = smoothdata(eda_ac,'rlowess','SmoothingFactor',0.05);
% eda_ac = smoothdata(Con_ac, 'movmean', 1000);

% t_a = t_a((50*F_ac):(155*F_ac)); 
% Con_ac = Con_ac((50*F_ac):(155*F_ac));
% eda_ac = eda_ac((50*F_ac):(155*F_ac));

% eda_ac = lowpass(eda_ac, 20, F_ac);
% 
% eda_ac = smoothdata(eda_ac, 'movmean', 100);
% fc = 0.2;
% [b, a] = butter(4, fc/(F_ac/2), 'low'); 
% eda_ac = filtfilt(b, a, eda_ac);

figure('Name', 'DC and AC excitation for EDA measurement');

subplot(2,1,1);
plot(t_d, Con_dc, 'b', 'LineWidth', 1);
hold on;
plot(t_d, eda_dc, 'r', 'LineWidth', 1);
hold off;
xlim([0 180]);
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Raw', 'Filtered');
title('DC Excitation');

subplot(2,1,2);
plot(t_a, Con_ac, 'b', 'LineWidth', 1);
hold on;
plot(t_a, eda_ac, 'r', 'LineWidth', 1);
hold off;
xlim([0 180]);
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Raw', 'Filtered');
title('AC Excitation');


figure('Name', 'AC excitation for EDA measurement');

subplot(2,1,1);
plot(t_a, Con_ac, 'b', 'LineWidth', 1);
hold on;
plot(t_a, eda_ac, 'r', 'LineWidth', 1);
hold off;
xlim([0 180]);
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Raw', 'Filtered');
title('AC Excitation');

subplot(2,1,2);
plot(t_a, eda_ac, 'r', 'LineWidth', 1);
hold off;
xlim([0 180]);
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Filtered');
title('AC Excitation');


figure('Name', 'AC excitation for EDA measurement');
plot(t_a, Con_ac, 'b', 'LineWidth', 1);
hold on;
plot(t_a, eda_ac, 'r', 'LineWidth', 1);
hold off;
xlim([0 180]);
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Raw', 'Filtered');
title('EDA measurement with AC excitation signal');


%% Amplificación Lock-in
%Señales de referencia
% fss = 10 * freq;
% tt = 0:1/fss:t_a(end);
% % tt = 0:1/fs_ac:t_a(end);
% ref_sin = sin(2 * pi * freq * tt);
% ref_cos = cos(2 * pi * freq * tt);
% 
% % figure('Name', 'Reference Signals')
% % subplot(211);
% % plot(tt, ref_sin);
% % title('Sin reference');
% % subplot(212);
% % plot(tt, ref_cos);
% % title('Cos reference');
% 
% % Igualar tamaño de vectores
% eda_repeated = repmat(eda_ac, 1, ceil(length(ref_sin) / length(eda_ac)));
% eda_repeated = eda_repeated(1:length(ref_sin));
% 
% % % figure('Name', 'AC result')
% % % plot(tt, eda_repeated);
% 
% % Multiplicación de la señal de EDA con las señales de referencia
% mixed_in_phase = eda_repeated .* ref_sin;
% mixed_in_quadrature = eda_repeated .* ref_cos;
%  
% % Filtro Butterworth para extraer señal de interés
% fc = 5; % Frecuencia de corte en Hz
% [b, a] = butter(1, fc / (fss / 2));
% in_phase_filtered = filtfilt(b, a, mixed_in_phase);
% quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);
% % 
% % % Cálculo de magnitud y ángulo de fase
% magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
% phase_angle = atan2(quadrature_filtered, in_phase_filtered);
% phase_angle = rad2deg(phase_angle);
% % 
% % Ajuste de longitud
% magnitude_ac = magnitude(1:length(t_a));
% phase_angle_ac = abs(phase_angle(1:length(t_a)));
% 
% % figure('Name', 'Magnitude and Phase angle')
% % subplot(211);
% % plot(t_a, magnitude_ac);
% % title('Magnitude');
% % subplot(212);
% % plot(t_a, phase_angle_ac);
% % title('Phase angle');
% 
% % Cálculo de conductancia y susceptancia
% angle = min(phase_angle_ac);
% G_ac = eda_ac .* cos(min(phase_angle_ac) * pi / 180);
% B_ac = eda_ac .* sin(min(phase_angle_ac) * pi / 180);
G_ac = eda_ac .* cos((angle) * pi / 180);
B_ac = eda_ac .* sin((angle) * pi / 180);

figure('Name', 'Conductance and Susceptance')
subplot(211);
plot(t_a, G_ac);
xlim([0 180]);
title('Conductance');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(212);
plot(t_a, B_ac);
xlim([0 180]);
title('Susceptance');
xlabel('Time (s)');
ylabel('EDA (µS)');


% Normalización restando la media
dc_normalized = eda_dc - mean(eda_dc);
ac_normalized = G_ac - mean(G_ac);
figure('Name', 'DC and AC Conductance')
% subplot(211);
plot(t_d, dc_normalized, 'b');
hold on;
plot(t_a, ac_normalized,'r');
hold off;
xlim([0 180]);
legend('DC', 'AC');
title('DC and AC Conductance');
xlabel('Time (s)');
ylabel('EDA (µS)');

%% Graficas articulo
t_a1 = t_a((68*F_ac):(128*F_ac));
t_a1 = t_a1 - t_a1(1);
% Con_ac = Con_ac/1000000;
% eda_ac = eda_ac/1000000;
figure('Name', 'EDA measurement with AC excitation') %DC_Signal_20250307_113248_2Hz.txt
plot(t_a1, Con_ac((68*F_ac):(128*F_ac)), 'b', 'LineWidth', 1);
hold on;
plot(t_a1, eda_ac((68*F_ac):(128*F_ac)), 'r', 'LineWidth', 1);
hold off;
xlim([0 60])
% xlabel('Time (s)');
% ylabel('EDA (uS)');
% legend('Raw', 'Filtered');
% title('EDA measurement with AC excitation signal');
xlabel('Tiempo (segundos)');
ylabel('EDA (uS)');
legend('Original', 'Filtrada');
title('Señal de EDA con excitación en AC');




