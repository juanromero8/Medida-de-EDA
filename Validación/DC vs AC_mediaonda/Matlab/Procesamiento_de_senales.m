clear all; close all; clc;
%%
DC_AC;
% openfig('EDA_y_normalizada.fig');
%%
% Algoritmo cvxEDA
eda = [eda_dc1 eda_ac1 eda_dc2 eda_ac2];
% Parámetros para cvxEDA
lambda = 50; % Parámetro de regularización
gamma = 100; % Parámetro de suavizado

%Matriz de resultados
tonic_components_original = zeros(length(eda_dc1), 4); % Componentes tónicos originales
phasic_components_original = zeros(length(eda_dc1), 4); % Componentes fásicos originales
tonic_components_smooth = zeros(length(eda_dc1), 4);    % Componentes tónicos suavizados
phasic_components_smooth = zeros(length(eda_dc1), 4);   % Componentes fásicos suavizados
tonic_component_original_smooth = zeros(length(eda_dc1), 4);
phasic_component_original_smooth = zeros(length(eda_dc1), 4);

reconstructed_signals = zeros(size(eda));               % Para almacenar las señales reconstruidas


%% Detección de SCR en la señal fásica
% Inicializar matrices de resultados para los SCR
SCR_peaks = cell(1, 4);  % Almacenar los picos detectados
SCR_locs = cell(1, 4);   % Almacenar las posiciones de los picos

% Parámetros de detección de picos
min_peak_prominence = 0.5;  % Prominencia mínima para considerar un SCR
min_peak_distance = F;      % Distancia mínima entre picos en segundos (ajusta según la frecuencia de muestreo)

% % Detectar los picos que representan los SCR
% [SCR_peaks, SCR_locs] = findpeaks(phasic_component, 'MinPeakProminence', min_peak_prominence, ...
%     'MinPeakDistance', min_peak_distance);

%Ciclo para procesar cada señal de EDA
for i = 1:4
    %Normalización de la señal
    data_eda_mean = mean(eda(:, i));
    data_eda_std = std(eda(:, i));
    data_eda_normalized = (eda(:, i) - data_eda_mean) / data_eda_std;

    % Implementación de cvxEDA
    [phasic_component, tonic_component] = cvxEDA(data_eda_normalized, lambda, gamma);

    %Resultados sin smooth
    tonic_components_original(:, i) = tonic_component; % Componente tónico original
    phasic_components_original(:, i) = phasic_component; % Componente fásico original

    %Aplicar Smooth a los componentes tónico y fásico
    tonic_component_original_smooth = smoothdata(tonic_components_original, 'rlowess', 'SmoothingFactor', 0.2);
    phasic_component_original_smooth = smoothdata(phasic_components_original, 'rlowess', 'SmoothingFactor', 0.2);

    % Reescalado de los componentes
    phasic_component_rescaled = phasic_component * data_eda_std;
    tonic_component_rescaled = tonic_component * data_eda_std + data_eda_mean;
    
    %Aplicar Smooth a los componentes tónico y fásico
    tonic_component_rescaled_smooth = smoothdata(tonic_component_rescaled, 'rlowess', 'SmoothingFactor', 0.2);
    phasic_component_rescaled_smooth = smoothdata(phasic_component_rescaled, 'rlowess', 'SmoothingFactor', 0.2);

    %Componentes suavizados
    tonic_components_smooth(:, i) = tonic_component_rescaled_smooth; % Componente tónico suavizado
    phasic_components_smooth(:, i) = phasic_component_rescaled_smooth; % Componente fásico suavizado

    % Reconstruir la señal original sumando los componentes tónico y fásico suavizados
    reconstructed_signal =  tonic_component_rescaled +  phasic_component_rescaled;

    % Almacenar la señal reconstruida
    reconstructed_signals(:, i) = reconstructed_signal;

    % Detección de SCR en la señal fásica rescalada
    [SCR_peaks{i}, SCR_locs{i}] = findpeaks(phasic_component, 'MinPeakProminence', min_peak_prominence, ...
                                      'MinPeakDistance', min_peak_distance);
%     [SCR_peaks{i}, SCR_locs{i}] = findpeaks(phasic_component_original_smooth, 'MinPeakProminence', min_peak_prominence, ...
%                                       'MinPeakDistance', min_peak_distance);

     % Verificar si hay picos detectados
%     if ~isempty(SCR_peaks)
%         fprintf('Se detectaron %d picos en la señal %d\n', length(SCR_peaks), i);
%     else
%         fprintf('No se detectaron picos en la señal %d\n', i);
%     end

    % Visualizar la señal fásica con los picos detectados
%     figure;
%     plot(t, phasic_component);
%     hold on;
%     plot(t(SCR_locs{i}), SCR_peaks{i}, 'r*');  % Marcar los picos detectados
%     title(sprintf('Phasic Component with Detected Peaks (Signal %d)', i));
%     xlabel('Time (s)');
%     ylabel('Phasic Amplitude');
%     hold off;

end

%Visualización de resultados
% for i = 1:4
%     figure(i); % Crear una nueva figura para cada señal
% %     set(gcf, 'Name', ['EDA Signal ' num2str(i)], 'NumberTitle', 'off'); % Título de la figura
%     
%     % Subgráfico 1: Señal original
%     subplot(4,1,1);
%     plot(t, eda(:,i));
%     title(['Original EDA Signal ' num2str(i)]);
%     xlabel('Time (s)');
%     ylabel('EDA (µS)');
%     
%     % Subgráfico 2: Señal original con componente tónico suavizado
%     subplot(4,1,2);
%     plot(t, tonic_components_smooth(:,i), 'r'); % Componente tónico suavizado
%     hold on;
%     plot(t, eda(:,i), 'b--'); % Señal original
%     title(['Original Signal and Tonic Component ' num2str(i)]);
%     xlabel('Time (s)');
%     ylabel('EDA (µS)');
%     legend('Tonic', 'Original');
%     hold off;
%     
%     % Subgráfico 3: Componente fásico original
%     subplot(4,1,3);
%     plot(t, phasic_components_original(:,i));
%     title(['Phasic Component ' num2str(i)]);
%     xlabel('Time (s)');
%     ylabel('Phasic Amplitude');
%     
%     % Subgráfico 4: Señal reconstruida vs original
%     subplot(4,1,4);
%     plot(t, reconstructed_signals(:,i), 'r'); % Señal reconstruida
%     hold on;
%     plot(t, eda(:,i), 'b--'); % Señal original
%     title(['Rebuilt and Original Signal ' num2str(i)]);
%     xlabel('Time (s)');
%     ylabel('EDA (µS)');
%     legend('Rebuilt', 'Original');
%     hold off;
% end

%% Comparación componentes tónico y fásico DC vs AC
figure(7);
subplot(3, 1, 1);
plot(t,eda(:,1),'b');
hold on;
plot(t,eda(:,3),'r');
hold off;
title('EDA Original Signal - Channel 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('DC', 'AC');

subplot(3, 1, 2);
% subplot(2, 1, 1);
plot(t,tonic_component_original_smooth(:,1),'b');
hold on;
plot(t,tonic_component_original_smooth(:,3),'r');
hold off;
title('Tonic Component - Channel 1');
xlabel('Time (s)');
ylabel('Tonic Component');
legend('DC', 'AC');

subplot(3, 1, 3);
% subplot(2, 1, 2);
plot(t,phasic_components_original(:,1),'b');
hold on;
plot(SCR_locs{1}/F, SCR_peaks{1}, '*'); % Marcar los SCR con círculos rojos
hold on;
plot(t,phasic_components_original(:,3),'r');
hold on;
plot(SCR_locs{3}/F, SCR_peaks{3}, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Phasic Component - Channel 1');
xlabel('Time (s)');
ylabel('Phasic Amplitude');
legend('DC', 'SCR-DC','AC','SCR-AC');
% legend('DC', 'AC');

figure(8);
subplot(3, 1, 1);
plot(t,eda(:,2),'b');
hold on;
plot(t,eda(:,4),'r');
hold off;
title('EDA Original Signal - Channel 2');
xlabel('Time (s)');
ylabel('EDA (µS)');
legend('DC', 'AC');

subplot(3, 1, 2);
% subplot(2, 1, 1);
plot(t,tonic_component_original_smooth(:,2),'b');
hold on;
plot(t,tonic_component_original_smooth(:,4),'r');
hold off;
title('Tonic Component - Channel 2');
xlabel('Time (s)');
ylabel('Tonic Component');
legend('DC', 'AC');

subplot(3, 1, 3);
plot(t,phasic_components_original(:,2),'b');
hold on;
plot(SCR_locs{2}/F, SCR_peaks{2}, '*'); % Marcar los SCR con círculos rojos
hold on;
plot(t,phasic_components_original(:,4),'r');
hold on;
plot(SCR_locs{4}/F, SCR_peaks{4}, '*'); % Marcar los SCR con círculos rojos
hold off;
title('Phasic Component - Channel 2');
xlabel('Time (s)');
ylabel('Phasic Amplitude');
legend('DC','SCR-DC','AC','SCR-AC');
% legend('DC', 'AC');

%% Error medio de ubicación de picos en las señales fásicas
phasic_error_channel1 = ((SCR_locs{1}/F) - (SCR_locs{3}/F));
mean_phasic_error_channel1 = abs(mean(phasic_error_channel1))

phasic_error_channel2 = ((SCR_locs{2}/F) - (SCR_locs{4}/F));
mean_phasic_error_channel2 = abs(mean(phasic_error_channel2))

%% Error señal tónica
tonic_error_channel1 = abs(tonic_component_original_smooth(:,1) - tonic_component_original_smooth(:,3));
mean_tonic_error_channel1 = abs(mean(tonic_error_channel1))

tonic_error_channel2 = abs(tonic_component_original_smooth(:,2) - tonic_component_original_smooth(:,4));
mean_tonic_error_channel2 = abs(mean(tonic_error_channel2))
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