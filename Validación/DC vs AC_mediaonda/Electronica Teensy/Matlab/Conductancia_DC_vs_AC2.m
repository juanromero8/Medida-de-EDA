clear all; close all; clc;

% Configuración inicial
delimiterIn = ','; 
headerlinesIn = 0;

% Lista de archivos
filePaths = {
    'Sebas\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_37_30_PM.txt',
    'Sebas\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_42_02_PM.txt',
    'Daniel\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_27_31_PM.txt',
    'Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',
    'Juan\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-02_12_18_PM.txt',
    'Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt'
};

% Inicializar un vector para el cálculo del porcentaje de aumento
mean_increase = zeros(1, length(filePaths));
percentage_increase = zeros(1, length(filePaths));

% Inicializar arreglo para los coeficientes de Pearson
pearson_coefficients = zeros(1, length(filePaths)); % Almacena los coeficientes

% Inicializar un vector para almacenar los valores de MAE
MAE_values = zeros(1, length(filePaths));

% Inicializar un vector para almacenar los valores de RMSE Raíz del Error
% cuadrático medio
MSE_values = zeros(1, length(filePaths));
RMSE_values = zeros(1, length(filePaths));

% Definir el límite de índices para el análisis de cambios de frecuencia
limite_indice = 3959;
threshold = 0.1; % Umbral de diferencia mínima para detectar un cambio

% Procesar cada archivo
for k = 1:length(filePaths)
    % Cargar datos
    data = importdata(filePaths{k}, delimiterIn, headerlinesIn);
    
    % Ejecutar el script auxiliar que procesa los datos (Look_in_bajasFreq_2)
    Look_in_bajasFreq_2; % Asegúrate de que este script esté en el mismo directorio o en el path

    % Extraer datos
    G = G_total;
    GDC = eda_dc;
    
    % Limitar las frecuencias a los primeros 3959 índices
    frecuencias = data(1:limite_indice, 4); % Solo hasta el índice 3959
    diffs = diff(frecuencias); % Calcular las diferencias
    frecuencia_changes = find(abs(diffs) > threshold); % Detectar cambios de frecuencia con umbral
    
    % Incluir el primer índice (el inicio de la primera frecuencia)
    frecuencia_changes = [1; frecuencia_changes];
    
    % Normalización
    eda_dc_normalizado = GDC - mean(GDC);
    eda_ac_normalizado = G - mean(G);

    % Coeficiente de Pearson
    R = corrcoef(eda_dc_normalizado, eda_ac_normalizado);
    pearson_coefficients(k) = R(1, 2); % Guardar el coeficiente en el arreglo
    disp(['Archivo ', num2str(k), ' - Coeficiente de Pearson: ', num2str(pearson_coefficients(k))]);

    % Calcular el MAE
    MAE_values(k) = mean(abs(eda_dc_normalizado - eda_ac_normalizado));
    disp(['Archivo ', num2str(k), ' - MAE: ', num2str(MAE_values(k))]);

    % Calcular MSE
    MSE_values(k) = mean((eda_dc_normalizado - eda_ac_normalizado).^2);
    
    % Calcular RMSE
    RMSE_values(k) = sqrt(MSE_values(k));
    disp(['Archivo ', num2str(k), ' - Raíz del Error Cuadrático Medio: ', num2str(RMSE_values(k))]);

    % Crear figura para cada archivo
    figure(k)
    subplot(2, 1, 1);
    plot(time_total, GDC, 'b');
    hold on;
    plot(time_total, G, 'r');
    plot(time_total, G-GDC, 'Color',[0.4660, 0.6740, 0.1880]);
    
    % Añadir líneas punteadas verticales para cambios de frecuencia y texto
    for i = 1:length(frecuencia_changes)
        % Línea punteada negra en el cambio de frecuencia
        xline(time_total(frecuencia_changes(i)), '--', 'Color', [0.6, 0.6, 0.6], 'LineWidth', 1); 
        
        % Extraer el primer valor de cada vector de frecuencias
        freq_value = freq_vectors{i}(1); % Obtener el primer valor de cada vector en freq_vectors
        
        % Mostrar el valor de la frecuencia justo después del índice correspondiente
        % Desplazar el texto a la derecha del índice de cambio
        text(time_total(frecuencia_changes(i)) + 0.01, max(G) - 0.5e-6, ...  % Ajuste de altura para visibilidad
            [num2str(freq_value) ' Hz'], ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10);
    end
    
    hold off;
    ylim([min(G-GDC)-1e-6 max(G)+1e-6])
    yline(0,'k--')
    title(['Original EDA Signal - Subject ', num2str(k)]);
    xlabel('Time (s)');
    ylabel('EDA (µS)');
    legend('DC', 'AC', 'AC-DC');
    
    subplot(2, 1, 2);
    plot(time_total, eda_dc_normalizado, 'b');
    hold on;
    plot(time_total, eda_ac_normalizado, 'r');
    
    % Añadir líneas punteadas verticales para cambios de frecuencia y texto
    for i = 1:length(frecuencia_changes)
        % Línea punteada negra en el cambio de frecuencia
        xline(time_total(frecuencia_changes(i)), '--', 'Color', [0.6, 0.6, 0.6], 'LineWidth', 1);
        
        % Extraer el primer valor de cada vector de frecuencias
        freq_value = freq_vectors{i}(1); % Obtener el primer valor de cada vector en freq_vectors
        
        % Mostrar el valor de la frecuencia justo después del índice correspondiente
        % Desplazar el texto a la derecha del índice de cambio
        text(time_total(frecuencia_changes(i)) + 0.01, max(eda_ac_normalizado) - 0.5e-6, ...  % Ajuste de altura para visibilidad
            [num2str(freq_value) ' Hz'], ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10);
    end
    
    hold off;
    title(['Standardized EDA Signal - Subject ', num2str(k)]);
    xlabel('Time (s)');
    ylabel('Standardized EDA');
    legend('DC', 'AC');
end








