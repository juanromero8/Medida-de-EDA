% clear all; close all; clc;
% JDRA_vs_Shimmer;
%% Algoritmo CVX EDA para EDA JDRA
% Parámetros para cvxEDA
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

% Normalización de la señal
data_eda_mean = mean(data_eda1);
data_eda_std = std(data_eda1); 
data_eda_normalized = (data_eda1 - data_eda_mean) / data_eda_std;

% Separar los componentes tónico y fásico usando la función cvxEDA
[phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma);

% Detección de SCR en la señal fásica
% Parámetros de detección de picos
min_peak_prominence = 0.075;  % Prominencia mínima para considerar un SCR
min_peak_distance = 1;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% Detectar los picos que representan los SCR
[SCR_peaks, SCR_locs] = findpeaks(phasic_component, 'MinPeakProminence', min_peak_prominence, ...
    'MinPeakDistance', min_peak_distance);

%% Algoritmo CVX EDA para Shimmer
% Parámetros para cvxEDA
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

% Normalización de la señal
data_eda_mean_shimmer = mean(eda_Shimmer_interpolado);
data_eda_std_shimmer = std(eda_Shimmer_interpolado);
data_eda_normalized_shimmer = (eda_Shimmer_interpolado - data_eda_mean_shimmer) / data_eda_std_shimmer;

% Implementación de cvxEDA
[phasic_component_shimmer, tonic_component_shimmer] = cvxEDA(data_eda_normalized_shimmer, lambda, gamma);

% Detectar los picos que representan los SCR
[SCR_peaks_shimmer, SCR_locs_shimmer] = findpeaks(phasic_component_shimmer, 'MinPeakProminence', min_peak_prominence, ...
    'MinPeakDistance', min_peak_distance);

%% Visualización de resultados
figure(1);
subplot(3, 1, 1);
plot(t,data_eda1,'b');
hold on;
plot(t,eda_Shimmer_interpolado,'r');
hold off;
title('Señal EDA Original');
xlabel('Tiempo');
ylabel('Conductancia (µS)');
legend('EDA JDRA', 'Shimmer');

subplot(3, 1, 2);
plot(t,tonic_component,'b');
hold on;
plot(t,tonic_component_shimmer,'r');
hold off;
title('Componente Tónico EDA JDRA vs Shimmer');
xlabel('Tiempo (s)');
ylabel('EDA (µS)');
legend('EDA JDRA', 'Shimmer');

subplot(3, 1, 3);
plot(t,phasic_component,'b');
hold on;
plot(SCR_locs/fs, SCR_peaks, '*'); % Marcar los SCR con círculos rojos
hold on;
plot(t,phasic_component_shimmer,'r');
hold on;
plot(SCR_locs_shimmer/fs, SCR_peaks_shimmer, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Componente Fásico EDA JDRA vs Shimmer');
xlabel('Tiempo (s)');
ylabel('EDA (µS)');
legend('EDA JDRA', 'Shimmer');
%%

% Función cvxEDA para calcular el componente fásico y tónico
function [phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma)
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
