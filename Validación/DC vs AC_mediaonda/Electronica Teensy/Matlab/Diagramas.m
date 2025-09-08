%% Sebas Sujeto 1_ pie dxo
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Sebas\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_37_30_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
Look_in_bajasFreq_2;
G11 = G_all;
B11 = B_all;

save('G11.mat','G11');
save('B11.mat','B11');


%% Sebas Sujeto 1_ pie izq
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Sebas\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_42_02_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
Look_in_bajasFreq_2;
G12 = G_all;
B12 = B_all;
save('G12.mat','G12');
save('B12.mat','B12');

%% Daniel Sujeto 2_ pie dxo
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Daniel\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-01_27_31_PM.txt',delimiterIn,headerlinesIn); % %Pie dxo
Look_in_bajasFreq_2;
G21 = G_all;
B21 = B_all;

save('G21.mat','G21');
save('B21.mat','B21');


%% Daniel Sujeto 2_ pie izq
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Daniel\AC_DC_2\izq_bajasFreq_Resistencia_20241023-01_32_23_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
Look_in_bajasFreq_2;
G22 = G_all;
B22 = B_all;

save('G22.mat','G22');
save('B22.mat','B22');


%% Juan Sujeto 3_ pie dxo
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Juan\AC_DC_2\dxo_bajasFreq_Resistencia_20241023-02_12_18_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
Look_in_bajasFreq_2;
G31 = G_all;
B31 = B_all;

save('G31.mat','G31');
save('B31.mat','B31');


%% Juan Sujeto 3_ pie izq
clear all; close all; clc;
% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('Juan\AC_DC_2\izq_bajasFreq_Resistencia_20241023-02_21_11_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
Look_in_bajasFreq_2;
G32 = G_all;
B32 = B_all;

save('G32.mat','G32');
save('B32.mat','B32');

%% Gráfico de cajas y bigotes - Conductancias
% Cargar datos guardados - Conductancias
% Lista de nombres de archivos a cargar
archivos_conductancia = {'G11.mat', 'G12.mat', 'G21.mat', 'G22.mat', 'G31.mat', 'G32.mat'};

% Definir las frecuencias asociadas a cada fila para usar como nombre de variables
frecuencias = [15, 20, 30, 40, 50, 60, 70, 80, 90, 100];

% Inicializar una estructura para almacenar todos los resultados de conductancia
resultados_conductancia = struct();
for i = 1:length(archivos_conductancia)
    % Cargar el archivo en una estructura temporal
    datos_conductancia = load(archivos_conductancia{i});
    
    % Obtener el nombre base del archivo sin la extensión
    nombre_variable_conductancia = archivos_conductancia{i}(1:end-4);
    
    % Acceder a la variable dentro del archivo cargado
    variable_datos_conductancia = datos_conductancia.(nombre_variable_conductancia);
    
    % Inicializar una subestructura en 'resultados' para este archivo
    resultados_conductancia.(nombre_variable_conductancia) = struct();
    
    % Calcular la media de cada celda y almacenarla con el nombre de frecuencia
    for j = 1:length(frecuencias)
        variable_frecuencia_conductancia = sprintf('%s_%d', nombre_variable_conductancia, frecuencias(j));
        resultados_conductancia.(nombre_variable_conductancia).(variable_frecuencia_conductancia) = mean(variable_datos_conductancia{j, 1});
    end
end

% Guardar todos los resultados en un archivo .mat
save('resultados_medias_conductancia.mat', 'resultados_conductancia');

% Inicializar un struct para almacenar los vectores de medias de cada frecuencia
medias_por_frecuencia_conductancia = struct();

% Crear un vector para cada frecuencia
for f = 1:length(frecuencias)
    freq_name = sprintf('f%d', frecuencias(f));
    medias_por_frecuencia_conductancia.(freq_name) = [];
end

% Recorrer los resultados para agrupar los valores medios de cada frecuencia
campos_resultados = fieldnames(resultados_conductancia);
for i = 1:length(campos_resultados)
    archivo = campos_resultados{i};
    for j = 1:length(frecuencias)
        freq_name = sprintf('%s_%d', archivo, frecuencias(j));
        valor_medio = resultados_conductancia.(archivo).(freq_name);
        freq_key = sprintf('f%d', frecuencias(j));
        medias_por_frecuencia_conductancia.(freq_key) = [medias_por_frecuencia_conductancia.(freq_key), valor_medio];
    end
end

% Guardar los vectores en un archivo .mat
save('medias_por_frecuencia_conductancia.mat', 'medias_por_frecuencia_conductancia');

%% Cargar datos guardados - Susceptancias
archivos_susceptancia = {'B11.mat', 'B12.mat', 'B21.mat', 'B22.mat', 'B31.mat', 'B32.mat'};
resultados_susceptancia = struct();
for i = 1:length(archivos_susceptancia)
    % Cargar el archivo en una estructura temporal
    datos_susceptancia = load(archivos_susceptancia{i});
    
    % Obtener el nombre base del archivo sin la extensión
    nombre_variable_susceptancia = archivos_susceptancia{i}(1:end-4);
    
    % Acceder a la variable dentro del archivo cargado
    variable_datos_susceptancia = datos_susceptancia.(nombre_variable_susceptancia);
    
    % Inicializar una subestructura en 'resultados' para este archivo
    resultados_susceptancia.(nombre_variable_susceptancia) = struct();
    
    % Calcular la media de cada celda y almacenarla con el nombre de frecuencia
    for j = 1:length(frecuencias)
        variable_frecuencia_susceptancia = sprintf('%s_%d', nombre_variable_susceptancia, frecuencias(j));
        resultados_susceptancia.(nombre_variable_susceptancia).(variable_frecuencia_susceptancia) = mean(variable_datos_susceptancia{j, 1});
    end
end

% Guardar todos los resultados en un archivo .mat
save('resultados_medias_susceptancia.mat', 'resultados_susceptancia');

% Inicializar un struct para almacenar los vectores de medias de cada frecuencia
medias_por_frecuencia_susceptancia = struct();

% Crear un vector para cada frecuencia
for f = 1:length(frecuencias)
    freq_name = sprintf('f%d', frecuencias(f));
    medias_por_frecuencia_susceptancia.(freq_name) = [];
end

% Recorrer los resultados para agrupar los valores medios de cada frecuencia
campos_resultados_susceptancia = fieldnames(resultados_susceptancia);
for i = 1:length(campos_resultados_susceptancia)
    archivo = campos_resultados_susceptancia{i};
    for j = 1:length(frecuencias)
        freq_name = sprintf('%s_%d', archivo, frecuencias(j));
        valor_medio = resultados_susceptancia.(archivo).(freq_name);
        freq_key = sprintf('f%d', frecuencias(j));
        medias_por_frecuencia_susceptancia.(freq_key) = [medias_por_frecuencia_susceptancia.(freq_key), valor_medio];
    end
end

% Guardar los vectores en un archivo .mat
save('medias_por_frecuencia_susceptancia.mat', 'medias_por_frecuencia_susceptancia');

%% Gráfico de cajas y bigotes para Conductancia
load('medias_por_frecuencia_conductancia.mat');

num_frecuencias = length(frecuencias);
data_conductancia = zeros(numel(medias_por_frecuencia_conductancia.f15), num_frecuencias);

for i = 1:num_frecuencias
    freq_name = sprintf('f%d', frecuencias(i));
    data_conductancia(:, i) = medias_por_frecuencia_conductancia.(freq_name)';
end

% Crear el gráfico de cajas y bigotes
figure;
boxplot(data_conductancia, 'Labels', string(frecuencias), 'Whisker', 1.5);
hold on;

% Calcular los valores medios de cada grupo (columna en 'data')
valores_medios_conductancia = median(data_conductancia);

% Dibujar una línea punteada conectando los valores medios de cada grupo
plot(1:length(frecuencias), valores_medios_conductancia, '--*', 'Color', 'r', 'LineWidth', 1, 'MarkerFaceColor', 'r');
xlabel('Frequency (Hz)');
ylabel('Conductance (uS)');
title('Conductance Variation');
hold off;
grid on;

% Crear el gráfico limpio solo con los valores medios
figure;
plot(1:length(frecuencias), valores_medios_conductancia, '--o', 'Color','b', 'LineWidth', 1, 'MarkerFaceColor', 'b');

% Configurar etiquetas y título opcionales
xticks(1:length(frecuencias));
% xticks(frecuencias);
xticklabels(string(frecuencias));
xlim([0, length(frecuencias) + 1]);
xlabel('Frequency (Hz)');
ylabel('Conductance (uS)');
title('Conductance');
grid on;


%% Gráfico de cajas y bigotes para Susceptancia
load('medias_por_frecuencia_susceptancia.mat');

data_susceptancia = zeros(numel(medias_por_frecuencia_susceptancia.f15), num_frecuencias);

for i = 1:num_frecuencias
    freq_name = sprintf('f%d', frecuencias(i));
    data_susceptancia(:, i) = medias_por_frecuencia_susceptancia.(freq_name)';
end

% Crear el gráfico de cajas y bigotes
figure;
boxplot(data_susceptancia, 'Labels', string(frecuencias), 'Whisker', 1.5);
hold on;

% Calcular los valores medios de cada grupo (columna en 'data')
valores_medios_susceptancia = median(data_susceptancia);

% Dibujar una línea punteada conectando los valores medios de cada grupo
plot(1:length(frecuencias), valores_medios_susceptancia, '--*', 'Color', 'r', 'LineWidth', 1, 'MarkerFaceColor', 'r');
xlabel('Frequency (Hz)');
ylabel('Susceptance (uS)');
title('Susceptance Variation');
hold off;
grid on;

% Crear el gráfico limpio solo con los valores medios
figure;
plot(1:length(frecuencias), valores_medios_susceptancia , '--o', 'Color','b', 'LineWidth', 1, 'MarkerFaceColor', 'b');
% plot(frecuencias, valores_medios_susceptancia , '--o', 'Color','b', 'LineWidth', 1, 'MarkerFaceColor', 'b');

% Configurar etiquetas y título opcionales
xticks(1:length(frecuencias));
% xticks(frecuencias);
xticklabels(string(frecuencias));
xlim([0, length(frecuencias) + 1]);
xlabel('Frequency (Hz)');
ylabel('Susceptance (uS)');
title('Susceptance');
grid on;

%% Gráfico de valores medios de conductancia y susceptancia
figure;
plot(1:length(frecuencias), valores_medios_conductancia, '--o', 'Color','b', 'LineWidth', 1, 'MarkerFaceColor', 'b');
hold on;
plot(1:length(frecuencias), valores_medios_susceptancia , '--o', 'Color','r', 'LineWidth', 1, 'MarkerFaceColor', 'r');

% Configurar etiquetas y título opcionales
xticks(1:length(frecuencias));
% xticks(frecuencias);
xticklabels(string(frecuencias));
xlim([0, length(frecuencias) + 1]);
xlabel('Frequency (Hz)');
ylabel('Conductance, Susceptance (uS)');
title('Conductance and Susceptance');
legend('Conductance', 'Susceptance');
grid on;

%%
figure;

% Primer eje Y para Conductancia
yyaxis left
plot(1:length(frecuencias), valores_medios_conductancia, '--o', 'Color', 'b', 'LineWidth', 1, 'MarkerFaceColor', 'b');
ylabel('Conductance (uS)'); % Etiqueta del eje y izquierdo

% Segundo eje Y para Susceptancia
yyaxis right
plot(1:length(frecuencias), valores_medios_susceptancia, '--o', 'Color', 'r', 'LineWidth', 1, 'MarkerFaceColor', 'r');
ylabel('Susceptance (uS)'); % Etiqueta del eje y derecho

% Configurar el eje X y las etiquetas
xticks(1:length(frecuencias));
xticklabels(string(frecuencias));
xlim([0, length(frecuencias) + 1]);

% Etiquetas y título
xlabel('Frequency (Hz)');
title('Conductance and Susceptance');
legend('Conductance', 'Susceptance', 'Location', 'best');
grid on;

