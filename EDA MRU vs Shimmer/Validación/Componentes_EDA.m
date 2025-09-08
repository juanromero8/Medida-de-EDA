clear all; close all; clc;
MRU_vs_Shimmer;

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
tonic_component_rescaled_smooth_shimmer = smoothdata(tonic_component_rescaled_shimmer,'rlowess','SmoothingFactor',0.15);

% Detección de SCR en la señal fásica
% Parámetros de detección de picos
% min_peak_prominence_shimmer = 0.4;  % Prominencia mínima para considerar un SCR
% min_peak_distance_shimmer = 1;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)
% 
% % Detectar los picos que representan los SCR
% [SCR_peaks_shimmer, SCR_locs_shimmer] = findpeaks(phasic_component_shimmer, 'MinPeakProminence', min_peak_prominence_shimmer, ...
%     'MinPeakDistance', min_peak_distance_shimmer);

% figure(1);
% subplot(2,1,1);
% plot(t, eda_Shimmer_interpolado);
% title('Original Shimmer Signal');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% 
% subplot(2,1,2);
% plot(t, tonic_component_rescaled_smooth_shimmer, 'r');
% hold on;
% plot(t, eda_Shimmer_interpolado, 'b--');
% title('Original Signal and Tonic Component');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('Tonic', 'Original');

%% Algoritmo CVX EDA para MRU

lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

% Normalización de la señal
data_eda_mean_mru = mean(data_eda);
data_eda_std_mru = std(data_eda);
data_eda_normalized_mru = (data_eda - data_eda_mean_mru) / data_eda_std_mru;

% Implementación de cvxEDA
[phasic_component_mru, tonic_component_mru] = cvxEDA(data_eda_normalized_mru, lambda, gamma);

% Reescalado de los componentes
phasic_component_rescaled_mru = phasic_component_mru * data_eda_std_mru;
tonic_component_rescaled_mru = tonic_component_mru * data_eda_std_mru + data_eda_mean_mru;

% Validación de que los componentes tónico y fásico suman la señal original
reconstructed_signal_mru = tonic_component_rescaled_mru + phasic_component_rescaled_mru;

tonic_component_smooth_mru = smoothdata(tonic_component_mru,'rlowess','SmoothingFactor',0.05);
tonic_component_rescaled_smooth_mru = smoothdata(tonic_component_rescaled_mru,'rlowess','SmoothingFactor',0.2);

% figure(2);
% subplot(2,1,1);
% plot(t, data_eda);
% title('Original MRU Signal');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% 
% subplot(2,1,2);
% plot(t, tonic_component_rescaled_smooth_mru, 'r');
% hold on;
% plot(t, data_eda, 'b--');
% title('Original Signal and Tonic Component');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('Tonic', 'Original');

figure(3)
subplot(2,1,1);
plot(t, data_eda, 'b');
hold on; 
plot(t, tonic_component_rescaled_smooth_mru, 'r');
xlim([t(1),t(end)]);
title('Señal de EDA - MRU');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('Original', 'SCL');

subplot(2,1,2);
plot(t, eda_Shimmer_interpolado, 'b');
hold on;
plot(t, tonic_component_rescaled_smooth_shimmer, 'r');
xlim([t(1),t(end)]);
title('Señal de EDA - Shimmer');
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('Original', 'SCL');

%% Estadísticas
%Valores medios de conductancia
MRU_SCL_media = mean(abs(tonic_component_rescaled_smooth_mru))
Shimmer_SCL_media = mean(abs(tonic_component_rescaled_smooth_shimmer))

% Cálculo del MAE (Mean Absolute Error)
% MAE = mean(abs(eda_Shimmer_normalizado - data_eda_normalizado));
MAE_SCL = abs(Shimmer_SCL_media - MRU_SCL_media);

% Cálculo de la desviación estándar de las diferencias
diferencias_SCL = (tonic_component_rescaled_smooth_shimmer - tonic_component_rescaled_smooth_mru);
Desviacion_SCL = std(diferencias_SCL);
Desviacion_SCL_MRU = std(tonic_component_rescaled_smooth_mru)
Desviacion_SCL_Shimmer = std(tonic_component_rescaled_smooth_shimmer)

% Cálculo del coeficiente de correlación de Pearson
r_SCL = corr(tonic_component_rescaled_smooth_shimmer(:), tonic_component_rescaled_smooth_mru(:));

% Cálculo de correlación de Spearman
[rho_SCL, pval] = corr(tonic_component_rescaled_smooth_mru(:), tonic_component_rescaled_smooth_shimmer(:), 'Type', 'Spearman');

% Mostrar resultados
fprintf('MAE: %.4f\n', MAE_SCL);
% fprintf('Desviación estándar de las diferencias: %.4f\n', Desviacion_SCL);
fprintf('Coeficiente de correlación de Pearson: %.4f\n', r_SCL);
fprintf('Coeficiente de correlación de Spearman: %.4f\n', rho_SCL);
fprintf('Valor p: %.4f\n', pval);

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