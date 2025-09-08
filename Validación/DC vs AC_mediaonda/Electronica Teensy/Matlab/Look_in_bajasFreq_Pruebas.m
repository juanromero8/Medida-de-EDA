clear all; close all; clc;
%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

%Sebas sujeto 1
% data = importdata('Sebas\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_37_30_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Sebas\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_42_02_PM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Daniel sujeto 2
% data = importdata('Daniel\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_27_31_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
data = importdata('Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Juan sujeto 3
% data = importdata('Juan\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-02_12_18_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq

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
Cskin2 = 1 ./ Rskin2(:,1);

% eda_signal = Rskin1(:,1);

eda_signal = Cskin1;
eda_signal = filtro_movil(Cskin1, 400)';

% Señal DC
eda_dc = filtro_movil(Cskin2, 400)';
eda_dc = eda_dc(1:end-1);

figure(1)
plot(t,eda_signal,'b');
title('Señal de EDA completa');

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
% freq15 = freq_vectors{1,1};
% time15 = time_vectors{1,1};
% eda15 = eda_vectors{1,1};
% 
% % eda_15 = (filtro_movil(eda15, 20))';
% % eda15 = (filtro_movil(eda15, 20))';
% 
% %Señales de referencia para Lock-in amplifiers
% fss = 10* freq15(1);
% % fss = 1000;
% tt = 0:1/fss:time15(end);
% ref_sin15 = sin(2 * pi * freq15(1) * tt);
% ref_cos15 = cos(2 * pi * freq15(1) * tt);
% % 
% %Igualar tamaño de vectores
% eda15_ = repmat(eda15, 1, ceil(length(ref_sin15) / length(eda15)));
% eda15_ = eda15_(1:length(ref_sin15)); % Recortar al tamaño de vec2
% 
% % Multiplicación de la señal de EDA con las señales de referencia
% mixed_in_phase = eda15_ .* ref_sin15;
% mixed_in_quadrature = eda15_ .* ref_cos15;
% 
% % Parámetros del filtro
% fc = 5; % Frecuencia de corte en Hz, lo suficientemente baja para captar solo la señal de interés
% [b, a] = butter(1, fc / (fss / 2)); % Filtro Butterworth de segundo orden
% 
% % Filtrar las señales mezcladas
% in_phase_filtered = filtfilt(b, a, mixed_in_phase);
% quadrature_filtered = filtfilt(b, a, mixed_in_quadrature);
% 
% % Magnitud y ángulo de fase
% magnitude = sqrt(in_phase_filtered.^2 + quadrature_filtered.^2);
% phase_angle = atan2(quadrature_filtered, in_phase_filtered);
% phase_angle = rad2deg(phase_angle);
% phase_angle = (filtro_movil(phase_angle, 400))';
% 
% phase_angle15 = abs(phase_angle(1:length(time15)));
% magnitude15 = magnitude(1:length(time15));
% 
% figure(3)
% subplot(3,1,1);
% plot(time15, eda15_(1:length(time15)));
% title('Señal de EDA con Ruido');
% xlabel('Tiempo (s)');
% ylabel('Amplitud');
% 
% subplot(3,1,2);
% plot(time15, magnitude15);
% title('Magnitud de la Señal de EDA');
% xlabel('Tiempo (s)');
% ylabel('Magnitud');
% 
% % Graficar el ángulo de fase
% subplot(3,1,3);
% plot(time15, phase_angle15);
% title('Ángulo de Fase de la Señal de EDA');
% xlabel('Tiempo (s)');
% ylabel('Ángulo de Fase (º)');

%% Conductancia y susceptancia
% %Conductancia
% G15 = eda_15 .* cos((mean(phase_angle15)) * pi / 180);
% %Susceptancia
% B15 = eda_15 .* sin((mean(phase_angle15)) * pi / 180);
% 
% %Conductancia
% G15 = eda15 .* cos((max(phase_angle15)) * pi / 180);
% %Susceptancia
% B15 = eda15 .* sin((max(phase_angle15)) * pi / 180);
% 
% %Conductancia
% % G15 = eda15_ .* cos((max(phase_angle15)) * pi / 180);
% % %Susceptancia
% % B15 = eda15_ .* sin((max(phase_angle15)) * pi / 180);
% 
% max_phase_angle = max(phase_angle15)
% 
% figure(4);
% subplot(3,1,1);
% plot(time15, eda15(1:length(time15)));
% ylim([min(G15)-1e-6 max(G15)+1e-6]);
% title('Admittance');
% xlabel('Tiempo (s)');
% ylabel('Admittance (S)');
% 
% subplot(3,1,2);
% plot(time15, G15(1:length(time15)));
% ylim([min(G15)-1e-6 max(G15)+1e-6]);
% title('Conductance');
% xlabel('Tiempo (s)');
% ylabel('Conductance (S)');
% 
% subplot(3,1,3);
% plot(time15, B15(1:length(time15)));
% % ylim([min(B15)-1e-6 max(B15)]);
% title('Susceptance');
% xlabel('Tiempo (s)');
% ylabel('Susceptance (S)');
% 
% 
% 
% %% Filtro de media móvil
% function yout = filtro_movil(y, vent)
%     yout = zeros(1, length(y)); % Inicializar salida
%     temp_vent = vent; % Ventana temporal
% 
%     for i = 1:length(y)
%         if i > length(y) - vent
%             temp_vent = length(y) - i + 1; % Ajustar ventana al final
%         end
% 
%         % Calcular la media de los elementos dentro de la ventana
%         yout(i) = sum(y(i:i + temp_vent - 1)) / length(y(i:i + temp_vent - 1));
%     end
% end

% Inicializar celdas para almacenar resultados
frecuencias = [15, 20, 30, 40, 50, 60, 70, 80, 90, 100];
num_frecuencias = 10;
magnitude_all = cell(num_frecuencias, 1);
phase_angle_all = cell(num_frecuencias, 1);
G_all = cell(num_frecuencias, 1);
B_all = cell(num_frecuencias, 1);
eda_all = cell(num_frecuencias, 1); 

for i = 1:num_frecuencias
    % Asignar los vectores correspondientes
    freq = freq_vectors{1, i};
    time = time_vectors{1, i};
    eda = eda_vectors{1, i};
    eda_all{i} = eda; 
    
    % Señales de referencia para Lock-in amplifiers
    fss = 10 * freq(1);
    tt = 0:1/fss:time(end);
    ref_sin = sin(2 * pi * freq(1) * tt);
    ref_cos = cos(2 * pi * freq(1) * tt);

    % Igualar tamaño de vectores
    eda_repeated = repmat(eda, 1, ceil(length(ref_sin) / length(eda)));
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
    phase_angle = filtro_movil(phase_angle, 400)';

    % Ajuste de longitud
    magnitude_all{i} = magnitude(1:length(time));
    phase_angle_all{i} = abs(phase_angle(1:length(time)));

    % Cálculo de conductancia y susceptancia
    G_all{i} = eda .* cos(max(phase_angle_all{i}) * pi / 180);
    B_all{i} = eda .* sin(max(phase_angle_all{i}) * pi / 180);
end

% Concatenar todos los resultados de G_all, B_all, eda_all y los vectores de tiempo
G_total = vertcat(G_all{:});
B_total = vertcat(B_all{:});
eda_total = vertcat(eda_all{:});
time_total = vertcat(time_vectors{:})';

% Visualización de resultados de cada frecuencia
% for i = 1:num_frecuencias
%     figure;
%     subplot(3,1,1);
% %     plot(time_vectors{1,i}, eda_vectors{1,i});
%     plot(time_vectors{1,i}, eda_all{i});
%     title(['EDA signal at ', num2str(freq_vectors{1,i}(1)), ' Hz']);
%     ylim([min(eda_all{i})-0.1e-6 max(eda_all{i})+0.1e-6])
%     xlabel('Time (s)');
%     ylabel('Siemens (S)');
% 
%     subplot(3,1,2);
%     plot(time_vectors{1,i}, magnitude_all{i});
%     title('EDA Signal - Magnitude');
%     ylim([min(magnitude_all{i})-0.5e-6 max(magnitude_all{i})+0.5e-6])
%     xlabel('Time (s)');
%     ylabel('Amplitude');
% 
%     subplot(3,1,3);
%     plot(time_vectors{1,i}, phase_angle_all{i});
%     ylim([min(phase_angle_all{i})-5 max(phase_angle_all{i})+5])
%     title('EDA Signal - Phase Angle');
%     xlabel('Time (s)');
%     ylabel('Phase Angle (º)');
% 
%     figure;
%     subplot(3,1,1);
%     plot(time_vectors{1,i}, eda_all{i});
%     title(['Admittance ', num2str(freq_vectors{1,i}(1)), ' Hz']);
%     ylim([min(eda_all{i})-0.1e-6 max(eda_all{i})+0.1e-6])
%     xlabel('Time (s)');
%     ylabel('Siemens (S)');
% 
%     subplot(3,1,2);
%     plot(time_vectors{1,i}, G_all{i});
%     ylim([min(G_all{i})-0.1e-6 max(G_all{i})+0.1e-6])
%     title('Conductance');
%     xlabel('Time (s)');
%     ylabel('Siemens (S)');
% 
%     subplot(3,1,3);
%     plot(time_vectors{1,i}, B_all{i});
%     ylim([min(B_all{i})-0.1e-6 max(B_all{i})+0.1e-6])
%     title('Susceptance');
%     xlabel('Time (s)');
%     ylabel('Siemens (S)');
% 
% end

% Visualización conjunta de todos los resultados
figure;
subplot(3,1,1);
plot(time_total, eda_total, 'DisplayName', 'Admittance');
title('Admittance');
xlabel('Time(s)');
ylabel('Siemens (S)');
    
subplot(3,1,2);
plot(time_total, G_total, 'DisplayName', 'Conductance');
title('Conductance');
xlabel('Time (s)');
ylabel('Siemens (S)');
    
subplot(3,1,3);
plot(time_total, B_total, 'DisplayName', 'Susceptance');
title('Susceptance');
xlabel('Time (s)');
ylabel('Siemens (S)');
%% 
change_points = change_points(2:end-1);

figure;
grid on;
plot(time_total, eda_total, 'b');
hold on;
plot(time_total, G_total,'r');
% plot(time_total, B_total,'g');
plot(time_total, B_total,'Color',[0.4660, 0.6740, 0.1880]);

% Mostrar la primera frecuencia (15 Hz) al inicio de la gráfica
text(time_total(1), max(eda_total) + 0.4e-6, sprintf('%.0f Hz', frecuencias(1)), ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', 'k');
for i = 1:length(change_points)
    % Dibujar línea vertical en el punto de cambio
    xline(time_total(change_points(i)), '--', 'Color', [0.6, 0.6, 0.6], 'LineWidth', 1);
    
    % Asegúrate de que el índice no exceda el tamaño de frequencies
    if i < length(change_points)
        % Mostrar el valor de la frecuencia al inicio del nuevo intervalo
        text(time_total(change_points(i)), max(eda_total) + 0.4e-6, sprintf('%.0f Hz', frecuencias(i+1)), ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', 'k');
    end
end
% Mostrar la última frecuencia (100 Hz) al inicio de la gráfica
text(time_total(change_points(end)), max(eda_total) + 0.4e-6, sprintf('%.0f Hz', frecuencias(end)), ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', 'k');
grid off;
hold off;
xlabel('Time (s)');
ylabel('Siemens (S)');
legend('Admittance', 'Conductance', 'Susceptance')
% title('Admittance variation - Subject 4');
title('Admittance variation');


figure;
plot(time_total, eda_dc,'b');
hold on;
plot(time_total, G_total,'r');
title('DC and AC conductance measurement');
xlabel('Time (s)');
ylabel('Siemens (S)');
legend('Conductance DC', 'Conductance AC')


%% Función de filtro de media móvil
function yout = filtro_movil(y, vent)
    yout = zeros(1, length(y)); % Inicializar salida
    temp_vent = vent; % Ventana temporal

    for i = 1:length(y)
        if i > length(y) - vent
            temp_vent = length(y) - i + 1; % Ajustar ventana al final
        end
        yout(i) = sum(y(i:i + temp_vent - 1)) / length(y(i:i + temp_vent - 1));
    end
end




