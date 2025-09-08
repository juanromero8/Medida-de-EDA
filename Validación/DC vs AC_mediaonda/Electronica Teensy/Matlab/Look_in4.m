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

% eda_signal = Rskin1(:,1);

eda_signal = Cskin1;

% Verifica que los tres vectores tengan la misma longitud
if length(t) ~= length(eda_signal) || length(t) ~= length(frequencies)
    error('Los vectores de tiempo, EDA y frecuencias deben tener la misma longitud.');
end

% Encuentra los índices donde cambia la frecuencia
change_points = [1; find(diff(frequencies) ~= 0) + 1; length(frequencies)];

% Inicializa celdas para almacenar los segmentos
time_segments = cell(length(change_points)-1, 1);
eda_segments = cell(length(change_points)-1, 1);
frequency_segments = cell(length(change_points)-1, 1);

% Separa cada segmento en función de los cambios de frecuencia
for i = 1:length(change_points)-1
    start_idx = change_points(i);
    end_idx = change_points(i+1) - 1;
    
    % Extrae el segmento de tiempo, señal EDA y frecuencia
    time_segments{i} = t(start_idx:end_idx);
    eda_segments{i} = eda_signal(start_idx:end_idx);
    frequency_segments{i} = frequencies(start_idx:end_idx);
end

% Visualización de cada segmento separado (opcional)
% for i = 1:length(time_segments)
%     figure;
%     subplot(3, 1, 1);
%     plot(time_segments{i}, eda_segments{i});
%     title(['Segmento EDA para Frecuencia ', num2str(frequency_segments{i}(1)), ' Hz']);
%     xlabel('Tiempo (s)');
%     ylabel('EDA');
% 
%     subplot(3, 1, 2);
%     plot(time_segments{i}, frequency_segments{i});
%     title('Frecuencia de AC en el Segmento');
%     xlabel('Tiempo (s)');
%     ylabel('Frecuencia (Hz)');
% end

% Vectores de tiempo
% Inicializar un arreglo de celdas para almacenar cada vector por separado
time_vectors = cell(1, length(time_segments));

% Guardar cada vector individualmente en una celda
for i = 1:length(time_segments)
    time_vectors{i} = time_segments{i};
end

% Vectores de frecuencia
freq_vectors = cell(1, length(frequency_segments));

% Guardar cada vector individualmente en una celda
for i = 1:length(frequency_segments)
    freq_vectors{i} = frequency_segments{i};
end

%Vectores de señal de EDA
eda_vectors = cell(1, length(eda_segments));

% Guardar cada vector individualmente en una celda
for i = 1:length(eda_segments)
    eda_vectors{i} = eda_segments{i};
end

%% Frecuencia de 15Hz
freq15 = freq_vectors{1,1};
time15 = time_vectors{1,1};
eda15 = eda_vectors{1,1};
% eda15 = 1 ./ eda15;

eda_15 = (filtro_movil(eda15, 20))';
eda15 = (filtro_movil(eda15, 20))';

% figure(1);
% plot(time15,eda15);

%Señales de referencia
fss = 10* freq15(1);
% fss = 1000;
tt = 0:1/fss:time15(end);
ref_sin15 = sin(2 * pi * freq15(1) * tt);
ref_cos15 = cos(2 * pi * freq15(1) * tt);
% ref_cos15 = cos(2 * pi * 100 * tt);

% figure(1);
% % plot(tt(1:length(eda15)),ref_sin15(1:length(eda15)))
% plot(tt,ref_cos15);


%% Multiplicación de la señal de EDA con las señales de referencia
% PROBAR A REPETIR VECTOR 
% Repetir vec1 para que coincida con la longitud de vec2
vec1_repeated = repmat(eda15, 1, ceil(length(ref_sin15) / length(eda15)));
vec1_repeated = vec1_repeated(1:length(ref_sin15)); % Recortar al tamaño de vec2

mixed_in_phase1 = vec1_repeated .* ref_sin15;
mixed_in_quadrature1 = vec1_repeated .* ref_cos15;

% Parámetros del filtro
fc = 5; % Frecuencia de corte en Hz, lo suficientemente baja para captar solo la señal de interés
[b, a] = butter(1, fc / (fss / 2)); % Filtro Butterworth de segundo orden

% Filtrar las señales mezcladas
in_phase_filtered1 = filtfilt(b, a, mixed_in_phase1);
quadrature_filtered1 = filtfilt(b, a, mixed_in_quadrature1);

% Magnitud y ángulo de fase
magnitude1 = sqrt(in_phase_filtered1.^2 + quadrature_filtered1.^2);
phase_angle1 = atan2(quadrature_filtered1, in_phase_filtered1);
phase_angle1 = rad2deg(phase_angle1);
% magnitude1 = (filtro_movil(magnitude1, 400))';
phase_angle1 = (filtro_movil(phase_angle1, 400))';

phase_angle15 = abs(phase_angle1(1:length(time15)));
magnitude15 = magnitude1(1:length(time15));
% Multiplicación elemento a elemento
% result = vec1_repeated .* vec2;
figure(3)
subplot(3,1,1);
plot(tt, vec1_repeated);
title('Señal de EDA con Ruido');
xlabel('Tiempo (s)');
ylabel('Amplitud');

subplot(3,1,2);
plot(tt, magnitude1);
title('Magnitud de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Magnitud');

% Graficar el ángulo de fase
subplot(3,1,3);
plot(tt, phase_angle1);
title('Ángulo de Fase de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Ángulo de Fase (º)');

figure(4)
subplot(3,1,1);
plot(time15, vec1_repeated(1:length(time15)));
title('Señal de EDA con Ruido');
xlabel('Tiempo (s)');
ylabel('Amplitud');

subplot(3,1,2);
plot(time15, magnitude15);
title('Magnitud de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Magnitud');

% Graficar el ángulo de fase
subplot(3,1,3);
plot(time15, phase_angle15);
title('Ángulo de Fase de la Señal de EDA');
xlabel('Tiempo (s)');
ylabel('Ángulo de Fase (º)');

%% Conductancia y susceptancia
%Conductancia
% G15 = magnitude15 .* cos((mean(phase_angle15)) * pi / 180);
% %Susceptancia
% B15 = magnitude15 .* sin((mean(phase_angle15)) * pi / 180);

% %Conductancia
% G15 = magnitude15 .* cos(phase_angle15' * pi / 180);
% %Susceptancia
% B15 = magnitude15 .* sin(phase_angle15' * pi / 180);

%Conductancia
% G15 = eda_15 .* cos(phase_angle15 * pi / 180);
%Susceptancia
% B15 = eda_15 .* sin(phase_angle15 * pi / 180);

G15 = eda_15 .* cos((mean(phase_angle15)) * pi / 180);
%Susceptancia
B15 = eda_15 .* sin((mean(phase_angle15)) * pi / 180);

figure(5);
subplot(3,1,1);
plot(time15, eda_15);
ylim([min(G15)-1e-6 max(G15)+1e-6]);
title('Admittance');
xlabel('Tiempo (s)');
ylabel('Admittance (S)');

subplot(3,1,2);
plot(time15, G15);
ylim([min(G15)-1e-6 max(G15)+1e-6]);
title('Conductance');
xlabel('Tiempo (s)');
ylabel('Conductance (S)');

subplot(3,1,3);
plot(time15, B15);
% ylim([min(B15)-1e-6 max(B15)]);
title('Susceptance');
xlabel('Tiempo (s)');
ylabel('Susceptance (S)');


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
