clear all; close all; clc;
%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

data = importdata('DC_Signal_20250410_151439_5Hz.txt',delimiterIn,headerlinesIn); %Señal Daniel experimentación AC 
t = data(:,1); %Tiempo
res = data(:,2); %Resistencia


fs = 1/mean(diff(t)); %Frecuencia de muestreo

t = t(20*fs:81*fs);
res = res(20*fs:81*fs);
t = t - t(1); %Normlización a cero de los vectores de tiempo

%Conversión digital - analógico
V_ali = 3.3; %Voltaje de alimentación

%Valores leídos en Vo de los sensores
res_data = (res * V_ali) / 4095; %Se divide por 4095 porque la resolución del ADC es de 12 bits

%Conversión al valor de resistencia de la piel
RO = 3000000;
Ga = 2;

R_data = (res_data(:,1) * RO) ./ ((V_ali * Ga) - res_data(:,1));

%CONDUCTANCIA
%Pie derecho
C_data = 1 ./ R_data;
C_data = C_data * 1000000;

%Filtro de medida móvil
eda = filtro_movil(C_data, 20)';

% eda = smoothdata(eda,20);

% eda2 = smoothdata(eda,"movmedian",25);

% eda2 = filtro_movil(eda, 10)';

eda2 = smoothdata(eda,'rlowess','SmoothingFactor',0.02);

figure(1)
plot(t,C_data,'b');
% hold on;
% plot(t,eda,'r');
hold on;
plot(t,eda2,'r');
hold off;
xlim([t(1),t(end)]);
xlabel('Tiempo (segundos)');
ylabel('EDA (µS)');
legend('EDA Sin Filtrar','EDA Filtrada');
title('Señal de EDA');


%% Función de filtro de media móvil
function yout = filtro_movil(y, vent)
    yout = zeros(1, length(y)); % Inicializar salida
    temp_vent = vent; % Ventana temporal

    for i = 1:length(y)
        if i > length(y) - vent
            temp_vent = length(y) - i + 1; % Ajustar ventana al final
        end
        yout(i) = sum(y(i:i + temp_vent - 1)) / length(y(i:i + temp_vent - 1));
    end
end

