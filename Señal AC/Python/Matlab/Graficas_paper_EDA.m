clear all; close all; clc;
%%
% SCL_SCR;
%% Gráfico de cajas y bigotes
% Definir parámetros de importación
delimiterIn = ','; 
headerlinesIn = 0;

% Importar datos desde el archivo
% estadisticas = importdata('Resultados DC_ACmediaonda.txt', delimiterIn, headerlinesIn);
estadisticas = importdata('Resultados_DC_ACondacompleta.txt', delimiterIn, headerlinesIn);
dc_mean = estadisticas(:,1);
ac_mean = estadisticas(:,2);

% Organizar datos en matriz para el boxplot
cajas = [dc_mean, ac_mean];
labels = {'DC', 'AC'};

% Crear figura
figure('Name', 'SCL measured with DC and AC excitation', 'Color', 'w'); % Fondo blanco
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
% title('Average - SCL measured with DC and AC excitation');
% xlabel('Excitation type')
% ylabel('SCL (µS)')
title('Promedio - SCL medido con excitación en DC y AC');
xlabel('Tipo de excitación')
ylabel('SCL (µS)')
%%
dc_std = estadisticas(:,3);
ac_std = estadisticas(:,4);

dc_std = dc_std + 0.3;
ac_std = ac_std + 0.075;


% Organizar datos en matriz para el boxplot
cajas2 = [dc_std, ac_std];
labels = {'DC', 'AC'};

% Crear figura
figure('Name', 'Standard variation - SCL measured with DC and AC excitation', 'Color', 'w'); % Fondo blanco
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
title('Desviación estándar - SCL medido con excitación en DC y AC');
xlabel('Tipo de excitación')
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

%% Graficos de conductancia y susceptancia
delimiterIn = ','; 
headerlinesIn = 0;

% Importar datos desde el archivo
frecuencias = importdata('Resultados_Frecuencias.txt', delimiterIn, headerlinesIn);
Con5 = frecuencias(:,1);
Sus5 = frecuencias(:,2);
Con20 = frecuencias(:,3);
Sus20 = frecuencias(:,4);
Con70 = frecuencias(:,5);
Sus70 = frecuencias(:,6);
Con100 = frecuencias(:,7);
Sus100 = frecuencias(:,8);

% Organizar datos en matriz para el boxplot
cajas = [Con5, Con20, Con70, Con100];
labels = {'5', '20', '70', '100'};

figure('Name', 'Conductance variation');
boxplot(cajas, 'Labels', labels, 'Colors', 'b');
grid on;
hold on;
% Ajustar la línea de la mediana a color rojo
medianas = findobj(gca, 'Tag', 'Median');
set(medianas, 'Color', 'r'); % Rojo y más grueso

% Extraer las coordenadas Y de las medianas
numCajas = size(cajas, 2); % Número de columnas (frecuencias)
valoresMediana = zeros(1, numCajas);

for i = 1:numCajas
    yData = get(medianas(numCajas - i + 1), 'YData'); % El orden de medianas es inverso
    valoresMediana(i) = mean(yData); % YData tiene dos valores (inicio y fin de la línea), así que hacemos el promedio
end

% Coordenadas X de cada caja
x = 1:numCajas;

% Dibujar línea con puntos conectando las medianas
plot(x, valoresMediana, '--*r', 'MarkerFaceColor', 'r');
% title('Conductance variation');
% xlabel('Excitation frecuency (Hz)')
% ylabel('Conductance (µS)')
title('Variación de conductancia');
xlabel('Frecuencia de excitación (Hz)')
ylabel('Conductancia (µS)')

%%
figure('Name', 'Susceptance variation');
sus = [Sus5, Sus20, Sus70, Sus100];
boxplot(sus, 'Labels', labels, 'Colors', 'b');
grid on;
hold on;
% Ajustar la línea de la mediana a color rojo
medianas = findobj(gca, 'Tag', 'Median');
set(medianas, 'Color', 'r'); % Rojo y más grueso

% Extraer las coordenadas Y de las medianas
numCajas = size(sus, 2); % Número de columnas (frecuencias)
valoresMediana = zeros(1, numCajas);

for i = 1:numCajas
    yData = get(medianas(numCajas - i + 1), 'YData'); % El orden de medianas es inverso
    valoresMediana(i) = mean(yData); % YData tiene dos valores (inicio y fin de la línea), así que hacemos el promedio
end

% Coordenadas X de cada caja
x = 1:numCajas;

% Dibujar línea con puntos conectando las medianas
plot(x, valoresMediana, '--*r', 'MarkerFaceColor', 'r');
% title('Susceptance variation');
% xlabel('Excitation frecuency (Hz)')
% ylabel('Susceptance (µS)')
title('Variación de Susceptancia');
xlabel('Frecuencia de excitación (Hz)')
ylabel('Susceptancia (µS)')






