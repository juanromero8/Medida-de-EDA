clear all; close all; clc;
%%
Lock_in_4;

%% Algoritmo CVX EDA para AC
% Parámetros para cvxEDA
% lambda = 50; % Parámetro de regularización
% gamma = 100; % Parámetro de suavizado

lambda = 100; % Parámetro de regularización
gamma = 20; % Parámetro de suavizado

% G_ac = G_ac-3;

% Normalización de la señal
data_eda_mean = mean(G_ac);
data_eda_std = std(G_ac);
data_eda_normalized = (G_ac - data_eda_mean) / data_eda_std;

% Implementación de cvxEDA
[phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma);

% Reescalado de los componentes
phasic_component_rescaled = phasic_component * data_eda_std;
tonic_component_rescaled = tonic_component * data_eda_std + data_eda_mean;

% Validación de que los componentes tónico y fásico suman la señal original
tonic_component_rescaled_smooth = smoothdata(tonic_component_rescaled,'rlowess','SmoothingFactor',0.2);
tonic_component_smooth = smoothdata(tonic_component,'rlowess','SmoothingFactor',0.02);

reconstructed_signal = tonic_component_rescaled + phasic_component_rescaled;

% Detección de SCR en la señal fásica
% Parámetros de detección de picos
min_peak_prominence = 0.2;  % Prominencia mínima para considerar un SCR
min_peak_distance = F_ac;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% Detectar los picos que representan los SCR
[SCR_peaks, SCR_locs] = findpeaks(phasic_component, 'MinPeakProminence', min_peak_prominence, ...
    'MinPeakDistance', min_peak_distance);

% Visualización de resultados
figure('Name', 'Original AC Signal and Tonic Component');
subplot(4,1,1);
plot(t_a, G_ac);
xlim([0 180])
title('Original AC signal');
xlabel('Time (s)');
ylabel('EDA (µS)');

subplot(4,1,2);
plot(t_a, tonic_component_rescaled_smooth, 'r');
hold on;
plot(t_a, G_ac, 'b--');
xlim([0 180])
title('Original Signal and Tonic Component');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Tonic', 'Original');

subplot(4,1,3);
plot(t_a, phasic_component);
hold on;
plot(SCR_locs/fs_a, SCR_peaks, '*'); % Marcar los SCR con círculos rojos
hold off;
xlim([0 180])
title('Phasic Component');
xlabel('Time (s)');
ylabel('Phasic Amplitude');

subplot(4,1,4);
plot(t_a, reconstructed_signal, 'r');
hold on;
plot(t_a, G_ac, 'b--');
hold off;
xlim([0 180])
title('Rebuilt and Original');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Rebuilt', 'Original');

%% Algoritmo CVX EDA para DC
% lambda = 50; % Parámetro de regularización
% gamma = 100; % Parámetro de suavizado

lambda = 100; % Parámetro de regularización
gamma = 20; % Parámetro de suavizado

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
% tonic_component_rescaled_smooth_dc = tonic_component_rescaled_dc;
tonic_component_rescaled_smooth_dc = smoothdata(tonic_component_rescaled_dc,'rlowess','SmoothingFactor',0.02);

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
plot(t_d, eda_dc);
xlim([0 180])
title('Original DC signal');
xlabel('Time (s)');
ylabel('EDA (µS)');

subplot(4,1,2);
plot(t_d, tonic_component_rescaled_smooth_dc, 'r');
hold on;
plot(t_d, eda_dc, 'b--');
hold off;
xlim([0 180])
title('Original Signal and Tonic Component');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Tonic', 'Original');

subplot(4,1,3);
plot(t_d, phasic_component_dc);
hold on;
plot(SCR_locs_dc/fs_d, SCR_peaks_dc, '*'); % Marcar los SCR con círculos rojos
hold off;
xlim([0 180])
title('Phasic Component');
xlabel('Time (s)');
ylabel('Phasic Amplitude');

subplot(4,1,4);
plot(t_d, reconstructed_signal_dc, 'r');
hold on;
plot(t_d, eda_dc, 'b--');
hold off;
xlim([0 180])
title('Rebuilt and Original');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('Rebuilt', 'Original');

%% Interpolación de vectores de SCL
scl_dc = tonic_component_rescaled_smooth_dc(:);
scl_ac = tonic_component_rescaled_smooth(:);
% scl_ac = scl_ac(1:length(scl_dc));
len_dc = length(scl_dc);
len_ac = length(scl_ac);

% Verifica si tienen el mismo tamaño
if len_dc ~= len_ac
    % Interpolación del vector más corto al tamaño del más largo
    if len_dc > len_ac
        % Reescalar scl_ac
        scl_ac = interp1(1:len_ac, scl_ac, linspace(1, len_ac, len_dc), 'linear')';
    else
        % Reescalar scl_dc
        scl_dc = interp1(1:len_dc, scl_dc, linspace(1, len_dc, len_ac), 'linear')';
    end
end

%% Promedios de conductancia y susceptancia
mean_G_ac = mean(G_ac)
mean_B_ac = mean(B_ac)


%% Promedios de la señal SCL
% SCL_dc_mean = mean(scl_dc)
% SCL_ac_mean = mean(scl_ac)
% %% Desviación estándar señal SCL
% SCL_dc_std = std(scl_dc)
% SCL_ac_std = std(scl_ac)
% %% Coeficiente de Pearson
% r = corr(scl_dc, scl_ac )
% %% Promedio del valor absoluto del error
% error = scl_dc - scl_ac;
% mae = mean(abs(error))
% %% Error cuadrático medio
% mse = mean((scl_dc - scl_ac).^2)
% %% Raíz del error cuadrático medio
% rmse = sqrt(mse)


%% Gráficas articulo EDA
% G_ac = G_ac-3;
% figure('Name','EDA signals')
% plot(t_d, eda_dc,'b');
% hold on;
% plot(t_a, G_ac,'r');
% hold off;
% % plot(t_a,B_ac, 'Color', [0.4660 0.6740 0.1880]);
% xlim([0 180])
% title('EDA signals');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('G_{DC}', 'G_{AC}');
% 
% figure('Name','EDA measurement with DC and AC excitation signals')
% subplot(2,1,1);
% plot(t_d, eda_dc,'b');
% hold on;
% plot(t_d, tonic_component_rescaled_smooth_dc,'r');
% hold off;
% xlim([0 180])
% title('EDA measurement with DC excitation signal');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('EDA signal', 'SCL');
% 
% subplot(2,1,2);
% plot(t_a, G_ac,'b');
% hold on;
% plot(t_a, tonic_component_rescaled_smooth,'r');
% hold off;
% xlim([0 180])
% title('EDA measurement with AC excitation signal');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('EDA signal', 'SCL');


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
