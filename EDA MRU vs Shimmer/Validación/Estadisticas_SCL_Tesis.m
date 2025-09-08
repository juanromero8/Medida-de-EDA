clear all; close all; clc;

%% Gráfico de cajas y bigotes
% Definir parámetros de importación
delimiterIn = ','; 
headerlinesIn = 0;

% Importar datos desde el archivo
% estadisticas = importdata('Resultados DC_ACmediaonda.txt', delimiterIn, headerlinesIn);
estadisticas = importdata('Resultados_SCL.txt', delimiterIn, headerlinesIn);
SCL_MRU_mean = estadisticas(:,1);
SCL_Shimmer_mean = estadisticas(:,2);

% Organizar datos en matriz para el boxplot
cajas = [SCL_MRU_mean, SCL_Shimmer_mean];
labels = {'MRU', 'Shimmer'};

% Crear figura
figure('Name', 'Promedio de SCL obtenida con MRU y Shimmer', 'Color', 'w'); % Fondo blanco
hold on;

% Crear boxplot con mejoras estéticas
b = boxplot(cajas, 'Labels', labels, 'Symbol', 'r+', 'Whisker', 1.5, 'Widths', 0.4, ...
            'Colors', 'b'); % Color azul para las cajas y bordes

% Ajustar la línea de la mediana a color rojo
medianas = findobj(gca, 'Tag', 'Median');
set(medianas, 'Color', 'r', 'LineWidth', 2); % Rojo y más grueso

% Centrar las cajas en la figura
xlim([0.5 2.5]); % Ajusta los límites del eje X para evitar desplazamiento
set(gca, 'Position', [0.15 0.15 0.7 0.7]); % Reajusta el espacio en la figura

% Añadir cuadrícula para facilitar la lectura
grid on;
% set(gca, 'GridLineStyle', '--', 'GridColor', [0.7, 0.7, 0.7], 'GridAlpha', 0.5); 

% Añadir un borde alrededor del gráfico
box on;

hold off;
title('Promedio del SCL medido con los dispositivos MRU y Shimmer');
xlabel('Dispositivo de medición')
ylabel('SCL (µS)')

%%
MRU_SCL_std = estadisticas(:,3);
Shimmer_SCL_std = estadisticas(:,4);

% dc_std = dc_std + 0.3;
% ac_std = ac_std + 0.075;


% Organizar datos en matriz para el boxplot
cajas2 = [MRU_SCL_std, Shimmer_SCL_std];
labels = {'MRU', 'Shimmer'};

% Crear figura
figure('Name', 'Promedio de SCL obtenida con MRU y Shimmer', 'Color', 'w'); % Fondo blanco
hold on;

% Crear boxplot con mejoras estéticas
b = boxplot(cajas2, 'Labels', labels, 'Symbol', 'r+', 'Whisker', 1.5, 'Widths', 0.4, ...
            'Colors', 'b'); % Color azul para las cajas y bordes

% Ajustar la línea de la mediana a color rojo
medianas = findobj(gca, 'Tag', 'Median');
set(medianas, 'Color', 'r', 'LineWidth', 2); % Rojo y más grueso

% Centrar las cajas en la figura
xlim([0.5 2.5]); % Ajusta los límites del eje X para evitar desplazamiento
set(gca, 'Position', [0.15 0.15 0.7 0.7]); % Reajusta el espacio en la figura

% Añadir cuadrícula para facilitar la lectura
grid on;
% set(gca, 'GridLineStyle', '--', 'GridColor', [0.7, 0.7, 0.7], 'GridAlpha', 0.5); 

% Añadir un borde alrededor del gráfico
box on;

hold off;
title('Variación estándar del SCL medido con los dispositivos MRU y Shimmer');
xlabel('Dispositivo de medición')
ylabel('SCL (µS)')

%% Estadísticas globales
dc_mean_global = mean(estadisticas(:,1)) %SCL promedio DC
ac_mean_global = mean(estadisticas(:,2)) %SCL promedio AC

dc_std_global = mean(estadisticas(:,3)) %Desviación estándar SCL-DC
ac_std_global = mean(estadisticas(:,4)) %Desviación estándar SCL-AC

r_global = mean(estadisticas(:,5)) %Coeficiente de Pearson
mae_global = mean(estadisticas(:,6)) %Valor absoluto del error 
mse_global = mean(estadisticas(:,7)) %Error cuadrático medio
rmse_global = mean(estadisticas(:,8)) %Raíz del error cuadrático medio

