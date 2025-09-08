%% Sebas Sujeto 1_ pie dxo
% clear all; close all; clc;
% % Cargar datos
% delimiterIn = ',';
% headerlinesIn = 0;
% 
% %Sebas sujeto 1
% % data = importdata('Sebas\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_37_30_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% % data = importdata('Sebas\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_42_02_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% 
% %Daniel sujeto 2
% % data = importdata('Daniel\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_27_31_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% % data = importdata('Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% 
% %Juan sujeto 3
% data = importdata('Juan\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-02_12_18_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
% % data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% 
% Look_in_bajasFreq_2;
% G = G_total;
% GDC = eda_dc;
% % B11 = B_all;
% 
% 
% eda_dc_normalizado = GDC - mean(GDC);
% eda_ac_normalizado = G - mean(G);
% 
% %Coeficiente de pearson
% R = corrcoef(eda_dc_normalizado, eda_ac_normalizado);
% 
% % El coeficiente de Pearson es el valor fuera de la diagonal
% pearson_coefficient = R(1, 2);
% disp(['El coeficiente de Pearson es: ', num2str(pearson_coefficient)]);
% 
% figure(1)
% subplot(2,1,1);
% plot(time_total,GDC,'b');
% hold on;
% plot(time_total,G,'r');
% hold off;
% title('Original EDA Signal');
% xlabel('Time (s)');
% ylabel('EDA (µS)');
% legend('DC measurement','AC measurement');
% subplot(2,1,2);
% plot(time_total,eda_dc_normalizado,'b');
% hold on;
% plot(time_total,eda_ac_normalizado,'r');
% hold off
% title('Standardized EDA Signal');
% xlabel('Time (s)');
% ylabel('Standardized EDA');
% legend('DC measurement','AC measurement');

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

%Inicializar un vector para el calculo del porcentaje de aumento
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


% Procesar cada archivo
for k = 1:length(filePaths)
    % Cargar datos
    data = importdata(filePaths{k}, delimiterIn, headerlinesIn);
    
    % Ejecutar el script auxiliar que procesa los datos (Look_in_bajasFreq_2)
    Look_in_bajasFreq_2; % Asegúrate de que este script esté en el mismo directorio o en el path

    % Extraer datos
    G = G_total;
    GDC = eda_dc;

%     boxplot([GDC, G], {'DC', 'AC'});
    %Porcentaje de aumento
%     mean_increase = ((G - GDC) ./ GDC) * 100;
    mean_increase = ((mean(G) - mean(GDC)) ./ mean(GDC)) * 100;
%     mean_increase = G - GDC;
%     percentage_increase(k) = mean(mean_increase);
    percentage_increase(k) = (mean_increase);
    disp(['Archivo ', num2str(k), ' - Aumento: ', num2str(percentage_increase(k))]);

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
    hold off;
    title(['Standardized EDA Signal - Subject ', num2str(k)]);
    xlabel('Time (s)');
    ylabel('Standardized EDA');
    legend('DC', 'AC');
    
%     subplot(3, 1, 3);
%     plot(time_total, abs(mean_increase), 'b');
%     grid on;
%     title(['Porcentaje de Aumento - Archivo ', num2str(k)]);
%     xlabel('Tiempo (s)');
%     ylabel('Porcentaje de Aumento (%)');
end

% Gráfico de barras y líneas
figure;
bar(pearson_coefficients, 'FaceColor', '#0072BD', 'FaceAlpha', 0.7); % Barras semi-transparentes
hold on;
plot(1:length(filePaths), pearson_coefficients, '-o', 'LineWidth', 1.5, 'Color', '#D95319'); % Línea
hold off;
xticks(1:length(filePaths));
xticklabels({'1', '2', '3', '4', '5', '6'});
xlabel('Subject');
ylabel('Pearson Coefficient');
title('Variation of Pearson Coefficient');
ylim([0, 1]); % Coeficiente limitado entre -1 y 1
grid on;
% legend('Barras', 'Tendencia');

%Valor medio del porcentaje de aumento
mean_increase_mean = mean(abs(percentage_increase(1:end)));
disp(['Valor medio del % Aumento: ', num2str(mean_increase_mean)]);

%Valor medio del coeficiente de Pearson
mean_pearson = mean(pearson_coefficients);
disp(['Valor medio del Coeficiente de Pearson: ', num2str(mean_pearson)]);

%Valor medio del MAE
mean_MAE = mean(MAE_values);
disp(['Valor medio del MAE: ', num2str(mean_MAE)]);

%Valor medio del RMSE
mean_RMSE = mean(RMSE_values);
disp(['Valor medio del RMSE: ', num2str(mean_RMSE)]);


