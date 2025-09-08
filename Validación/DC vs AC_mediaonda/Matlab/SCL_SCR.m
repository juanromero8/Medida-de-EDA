clear all; close all; clc;
%%
DC_AC;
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
figure('Name', 'Original AC Signal and Tonic Component');
subplot(4,1,1);
plot(t, G_ac);
title('Conductance');
xlabel('Time (s)');
ylabel('EDA (µS)');

subplot(4,1,2);
plot(t, tonic_component_rescaled_smooth, 'r');
hold on;
plot(t, G_ac, 'b--');
title('Original Signal and Tonic Component');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Tonic', 'Original');

subplot(4,1,3);
plot(t, phasic_component);
hold on;
plot(SCR_locs/fs, SCR_peaks, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Phasic Component');
xlabel('Time (s)');
ylabel('Phasic Amplitude');
% legend('Componente Fásico','SCR');

subplot(4,1,4);
plot(t, reconstructed_signal, 'r');
hold on;
plot(t, G_ac, 'b--');
title('Rebuilt and Original');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Rebuilt', 'Original');

%% Algoritmo CVX EDA para DC
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

eda_dc = eda_dc1;

% Normalización de la señal
data_eda_mean_dc = mean(eda_dc);
data_eda_std_dc = std(eda_dc);
data_eda_normalized_dc = (eda_dc - data_eda_mean_dc) / data_eda_std_dc;

% Implementación de cvxEDA
[phasic_component_dc, tonic_component_dc] = cvxEDA(data_eda_normalized_dc, lambda, gamma);

% Reescalado de los componentes
phasic_component_rescaled_dc = phasic_component_dc * data_eda_std_dc;
tonic_component_rescaled_dc = tonic_component_dc * data_eda_std_dc + data_eda_mean_dc;

% Validación de que los componentes tónico y fásico suman la señal original
reconstructed_signal_dc = tonic_component_rescaled_dc + phasic_component_rescaled_dc;

tonic_component_smooth_dc = smoothdata(tonic_component_dc,'rlowess','SmoothingFactor',0.05);
tonic_component_rescaled_smooth_dc = smoothdata(tonic_component_rescaled_dc,'rlowess','SmoothingFactor',0.2);

% Detección de SCR en la señal fásica
% Parámetros de detección de picos
min_peak_prominence_dc = 0.4;  % Prominencia mínima para considerar un SCR
min_peak_distance_dc = 1;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% Detectar los picos que representan los SCR
[SCR_peaks_dc, SCR_locs_dc] = findpeaks(phasic_component_dc, 'MinPeakProminence', min_peak_prominence_dc, ...
    'MinPeakDistance', min_peak_distance_dc);

% Visualización de resultados
figure('Name','Original DC Signal and Tonic Component');
subplot(4,1,1);
plot(t, eda_dc);
title('Original Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');

subplot(4,1,2);
plot(t, tonic_component_rescaled_smooth_dc, 'r');
hold on;
plot(t, eda_dc, 'b--');
title('Original Signal and Tonic Component');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Tonic', 'Original');

subplot(4,1,3);
plot(t, phasic_component_dc);
hold on;
plot(SCR_locs_dc/fs, SCR_peaks_dc, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Phasic Component');
xlabel('Time (s)');
ylabel('Phasic Amplitude');

subplot(4,1,4);
plot(t, reconstructed_signal_dc, 'r');
hold on;
plot(t, eda_dc, 'b--');
title('Rebuilt and Original');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Rebuilt', 'Original');

scl_dc = tonic_component_rescaled_smooth_dc;
scl_ac = tonic_component_rescaled_smooth;

%% Promedios de la señal SCL
SCL_dc_mean = mean(scl_dc)
SCL_ac_mean = mean(scl_ac)
%% Desviación estándar señal SCL
SCL_dc_std = std(scl_dc)
SCL_ac_std = std(scl_ac)
%% Coeficiente de Pearson
r = corr(scl_dc, scl_ac )
%% Promedio del valor absoluto del error
error = scl_dc - scl_ac;
mae = mean(abs(error))
%% Error cuadrático medio
mse = mean((scl_dc - scl_ac).^2)
%% Raíz del error cuadrático medio
rmse = sqrt(mse)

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