clear all; close all; clc;
JDRA_vs_Shimmer;
Conductancia_Susceptancia;

%% Algoritmo CVX EDA para AC
% Parámetros para cvxEDA
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

% Normalización de la señal
data_eda_mean = mean(G_ac);
data_eda_std = std(G_ac);
data_eda_normalized = (G_ac - data_eda_mean) / data_eda_std;

% data_eda_mean = mean(data_eda1);
% data_eda_std = std(data_eda1);
% data_eda_normalized = (data_eda1 - data_eda_mean) / data_eda_std;

% Implementación de cvxEDA
[phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma);

% Reescalado de los componentes
phasic_component_rescaled = phasic_component * data_eda_std;
tonic_component_rescaled = tonic_component * data_eda_std + data_eda_mean;

% Validación de que los componentes tónico y fásico suman la señal original
tonic_component_rescaled_smooth = smoothdata(tonic_component_rescaled,'rlowess','SmoothingFactor',0.05);
tonic_component_smooth = smoothdata(tonic_component,'rlowess','SmoothingFactor',0.2);

reconstructed_signal = tonic_component_rescaled + phasic_component_rescaled;



% Detección de SCR en la señal fásica
% Parámetros de detección de picos
min_peak_prominence = 0.2;  % Prominencia mínima para considerar un SCR
min_peak_distance = F;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% Detectar los picos que representan los SCR
[SCR_peaks, SCR_locs] = findpeaks(phasic_component, 'MinPeakProminence', min_peak_prominence, ...
    'MinPeakDistance', min_peak_distance);

% Visualización de resultados
% figure(1);
% subplot(4,1,1);
% plot(t, G_ac);
% title('Conductance');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% 
% subplot(4,1,2);
% plot(t, tonic_component_rescaled_smooth, 'r');
% hold on;
% plot(t, G_ac, 'b--');
% title('Original Signal and Tonic Component');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('Tonic', 'Original');
% 
% subplot(4,1,3);
% plot(t, phasic_component);
% hold on;
% plot(SCR_locs/fs, SCR_peaks, '*'); % Marcar los SCR con círculos rojos
% hold off;
% title('Phasic Component');
% xlabel('Time (s)');
% ylabel('Phasic Amplitude');
% % legend('Componente Fásico','SCR');
% 
% subplot(4,1,4);
% plot(t, reconstructed_signal, 'r');
% hold on;
% plot(t, G_ac, 'b--');
% title('Rebuilt and Original');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('Rebuilt', 'Original');

%% Algoritmo CVX EDA para Shimmer
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

% Normalización de la señal
data_eda_mean_shimmer = mean(eda_Shimmer_interpolado);
data_eda_std_shimmer = std(eda_Shimmer_interpolado);
data_eda_normalized_shimmer = (eda_Shimmer_interpolado - data_eda_mean_shimmer) / data_eda_std_shimmer;

% Implementación de cvxEDA
[phasic_component_shimmer, tonic_component_shimmer] = cvxEDA(data_eda_normalized_shimmer, lambda, gamma);

% Reescalado de los componentes
phasic_component_rescaled_shimmer = phasic_component_shimmer * data_eda_std_shimmer;
tonic_component_rescaled_shimmer = tonic_component_shimmer * data_eda_std_shimmer + data_eda_mean_shimmer;

% Validación de que los componentes tónico y fásico suman la señal original
reconstructed_signal_shimmer = tonic_component_rescaled_shimmer + phasic_component_rescaled_shimmer;

tonic_component_smooth_shimmer = smoothdata(tonic_component_shimmer,'rlowess','SmoothingFactor',0.05);
tonic_component_rescaled_smooth_shimmer = smoothdata(tonic_component_rescaled_shimmer,'rlowess','SmoothingFactor',0.2);

% Detección de SCR en la señal fásica
% Parámetros de detección de picos
min_peak_prominence_shimmer = 0.4;  % Prominencia mínima para considerar un SCR
min_peak_distance_shimmer = 1;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% Detectar los picos que representan los SCR
[SCR_peaks_shimmer, SCR_locs_shimmer] = findpeaks(phasic_component_shimmer, 'MinPeakProminence', min_peak_prominence_shimmer, ...
    'MinPeakDistance', min_peak_distance_shimmer);

% Visualización de resultados
figure(2);
subplot(4,1,1);
plot(t, eda_Shimmer_interpolado);
title('Original Shimmer Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');

subplot(4,1,2);
plot(t, tonic_component_rescaled_smooth_shimmer, 'r');
hold on;
plot(t, eda_Shimmer_interpolado, 'b--');
title('Original Signal and Tonic Component');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Tonic', 'Original');

subplot(4,1,3);
plot(t, phasic_component_shimmer);
hold on;
plot(SCR_locs_shimmer/fs, SCR_peaks_shimmer, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Phasic Component');
xlabel('Time (s)');
ylabel('Phasic Amplitude');

subplot(4,1,4);
plot(t, reconstructed_signal_shimmer, 'r');
hold on;
plot(t, eda_Shimmer_interpolado, 'b--');
title('Rebuilt and Original');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Rebuilt', 'Original');

%% Gráficos artículo 
eda_Shimmer_interpolado = eda_Shimmer_interpolado * 1000000;
%%
figure('Name','EDA signal')
plot(t,eda_Shimmer_interpolado, 'b');
hold on;
plot(t,G_ac, 'r');
hold on;
plot(t,B_ac, 'Color', [0.4660 0.6740 0.1880]);
hold off;
xlim([0 t(end)])
title('EDA signals');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('G_{DC}', 'G_{AC}', 'B_{AC}');

%% Componente tonico de la señal de EDA
figure('Name', 'Tonic component');
subplot(2,1,1);
plot(t, eda_Shimmer_interpolado, 'b');
hold on;
plot(t, tonic_component_rescaled_smooth_shimmer, 'r');
hold off;
xlim([0 t(end)])
% sgtitle('EDA measurement with DC excitation signal');
title('EDA measurement with DC excitation signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('EDA signal', 'SCL');

subplot(2,1,2);
plot(t, G_ac, 'b');
hold on;
plot(t, tonic_component_rescaled_smooth, 'r');
hold off;
xlim([0 t(end)])
title('EDA measurement with AC excitation signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('EDA signal', 'SCL');



% figure('Name','EDA signal')
% 
% yyaxis left % Primer eje Y (izquierdo)
% plot(t, eda_Shimmer_interpolado, 'b'); 
% hold on;
% plot(t, G_ac, 'r'); 
% ylabel('EDA (µS)'); % Etiqueta para el eje izquierdo
% 
% yyaxis right % Segundo eje Y (derecho)
% plot(t, B_ac, 'g'); 
% ylabel('B_{AC} (µS)'); % Etiqueta para el eje derecho
% 
% hold off;
% xlim([0 t(end)])
% title('EDA signals');
% xlabel('Time (s)');
% legend('G_{DC}', 'G_{AC}', 'B_{AC}');




%% Función cvxEDA para calcular el componente fásico y tónico
function [phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma)
    % Preprocesamiento
    %data_detrend = detrend(data_eda);
    
    % Dimensiones
    n = length(data_eda_normalized);
    
   
   % Matrices para diferencias discretas de primer y segundo orden
    D1 = spdiags([-ones(n-1,1) ones(n-1,1)], [0 1], n-1, n);
    D2 = spdiags([ones(n-2,1) -2*ones(n-2,1) ones(n-2,1)], [0 1 2], n-2, n);

    % Optimización con CVX
    cvx_begin quiet
        variables phasic_component(n) tonic_component(n)
        
        % Reformulación para evitar excesiva penalización del componente fásico
        minimize(norm(phasic_component, 1) + lambda * norm(D1*tonic_component, 1) ...
            + gamma * sum_square(data_eda_normalized(:) - tonic_component - phasic_component))
    cvx_end
end