clear all; close all; clc;
%%
% Especificar la ruta del archivo JSON
filename = 'Resistencia__20241017-11_24_45_AM.json'; % Asegúrate de que la ruta sea correcta

% Abrir el archivo JSON
fid = fopen(filename, 'r');  % Abre el archivo en modo lectura
rawData = fread(fid, '*char')';  % Lee todo el contenido como caracteres
fclose(fid);  % Cierra el archivo

% Decodificar el contenido JSON
data = jsondecode(rawData);
dataCell = data{1};

% Extraer los vectores
vector1 = dataCell{1}; % Accede al primer vector
vector2 = dataCell{2}; % Accede al segundo vector
vector3 = dataCell{3}; % Accede al tercer vector
fs = 1/mean(diff(vector1));
