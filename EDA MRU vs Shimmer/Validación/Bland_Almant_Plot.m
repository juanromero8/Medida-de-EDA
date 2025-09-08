clear all; close all; clc;
delimiterIn = ',';
headerlinesIn = 0;

datos = importdata('Resultados_promedio.txt',delimiterIn,headerlinesIn);
sujetos = datos(:,1);
MRU = datos(:,2);
Shimmer = datos(:,3);



%% Bland Altman 
Promedio = (Shimmer + MRU) / 2;
eda_dif = abs(Shimmer - MRU);
% eda_dif = Shimmer - MRU;
figure(1)
% subplot(2,1,1);
scatter(Promedio, eda_dif, 'filled');
xlabel('Promedio de las mediciones');
ylabel('Diferencia entre las mediciones');
title('Gráfico Bland-Altman');
grid on;

% Agregar líneas para la media de las diferencias y los límites de acuerdo
media_diferencias = mean(eda_dif);
limite_superior = mean(eda_dif) + 1.96 * std(eda_dif);
limite_inferior = mean(eda_dif) - 1.96 * std(eda_dif);
hold on;
plot([0.1, 0.8], [media_diferencias, media_diferencias], 'r--', 'LineWidth', 2);
plot([0.1, 0.8], [limite_superior, limite_superior], 'k--', 'LineWidth', 1);
plot([0.1, 0.8], [limite_inferior, limite_inferior], 'k--', 'LineWidth', 1);
% legend({'Diferencia media', 'Límites de acuerdo'}, 'Location', 'best');
xlim([0.1 0.8]);
ylim([0.07 0.28]);
hold off;