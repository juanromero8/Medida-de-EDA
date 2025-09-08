clear all; close all; clc;
%% Cargar datos
delimiterIn = ',';
headerlinesIn = 0;

%Pie derecho
data_dxo = importdata('device_1_20250131_132312.txt',delimiterIn,headerlinesIn);
t_dxo = data_dxo(:,1); %Tiempo
hallux_dxo = data_dxo(:,2); %Hallux
ante_dxo = data_dxo(:,3); %Medio pie
medio_dxo = data_dxo(:,4); %Ante pie
talon_dxo = data_dxo(:,5); %talón

%Pie izquierdo
data_izq = importdata('device_2_20250131_132312.txt',delimiterIn,headerlinesIn);
t_izq = data_izq(:,1); %Tiempo
hallux_izq = data_izq(:,2); %Hallux
ante_izq = data_izq(:,3); %Medio pie
medio_izq = data_izq(:,4); %Ante pie
talon_izq = data_izq(:,5); %talón

t_d = t_dxo - t_dxo(1); %Normlización a cero de los vectores de tiempo
t_i = t_izq - t_izq(1);

fs_d = 1/mean(diff(t_d)); %Frecuencia de muestreo
fs_i = 1/mean(diff(t_i));

%Conversión digital - analógico
V_ali = 3.3; %Voltaje de alimentación

%Valores leídos en Vo de los sensores
%Pie derecho
res_hallux_dxo = (hallux_dxo * V_ali) / 4095; %Se divide por 4095 porque la resolución del ADC es de 12 bits
res_ante_dxo = (ante_dxo * V_ali) / 4095;
res_medio_dxo = (medio_dxo * V_ali) / 4095;
res_talon_dxo = (talon_dxo * V_ali) / 4095;
%Pie izquierdo
res_hallux_izq = (hallux_izq * V_ali) / 4095; %Se divide por 4095 porque la resolución del ADC es de 12 bits
res_ante_izq = (ante_izq * V_ali) / 4095;
res_medio_izq = (medio_izq * V_ali) / 4095;
res_talon_izq = (talon_izq * V_ali) / 4095;

%Conversión al valor de resistencia de la piel
RO = 3000000;
Ga = 2;
%Pie derecho
R_hallux_dxo = (res_hallux_dxo(:,1) * RO) ./ ((V_ali * Ga) - res_hallux_dxo(:,1));
R_ante_dxo = (res_ante_dxo(:,1) * RO) ./ ((V_ali * Ga) - res_ante_dxo(:,1));
R_medio_dxo = (res_medio_dxo(:,1) * RO) ./ ((V_ali * Ga) - res_medio_dxo(:,1));
R_talon_dxo = (res_talon_dxo(:,1) * RO) ./ ((V_ali * Ga) - res_talon_dxo(:,1));
%Pie izquierdo
R_hallux_izq = (res_hallux_izq(:,1) * RO) ./ ((V_ali * Ga) - res_hallux_izq(:,1));
R_ante_izq = (res_ante_izq(:,1) * RO) ./ ((V_ali * Ga) - res_ante_izq(:,1));
R_medio_izq = (res_medio_izq(:,1) * RO) ./ ((V_ali * Ga) - res_medio_izq(:,1));
R_talon_izq = (res_talon_izq(:,1) * RO) ./ ((V_ali * Ga) - res_talon_izq(:,1));

%CONDUCTANCIA
%Pie derecho
C_hallux_dxo = 1 ./ R_hallux_dxo;
C_ante_dxo = 1 ./ R_ante_dxo;
C_medio_dxo = 1 ./ R_medio_dxo;
C_talon_dxo = 1 ./ R_talon_dxo;
%Pie izquierdo
C_hallux_izq = 1 ./ R_hallux_izq;
C_ante_izq = 1 ./ R_ante_izq;
C_medio_izq = 1 ./ R_medio_izq;
C_talon_izq = 1 ./ R_talon_izq;

%Filtro de medida móvil
%Pie derecho
eda_hallux_dxo = filtro_movil(C_hallux_dxo, 20)';
eda_ante_dxo = filtro_movil(C_ante_dxo, 20)';
eda_medio_dxo = filtro_movil(C_medio_dxo, 20)';
eda_talon_dxo = filtro_movil(C_talon_dxo, 20)';
%Pie izquierdo
eda_hallux_izq = filtro_movil(C_hallux_izq, 20)';
eda_ante_izq = filtro_movil(C_ante_izq, 20)';
eda_medio_izq = filtro_movil(C_medio_izq, 20)';
eda_talon_izq = filtro_movil(C_talon_izq, 20)';

figure(1)
%tittle('EDA measurement')
subplot(2,2,1);
plot(t_d,C_hallux_dxo,'b');
hold on;
plot(t_d,eda_hallux_dxo,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered');
title('Hallux');

subplot(2,2,2);
plot(t_d,C_ante_dxo,'b');
hold on;
plot(t_d,eda_ante_dxo,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered');
title('Antepie');

subplot(2,2,3);
plot(t_d,C_medio_dxo,'b');
hold on;
plot(t_d,eda_medio_dxo,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered');
title('Mediopie');

subplot(2,2,4);
plot(t_d,C_talon_dxo,'b');
hold on;
plot(t_d,eda_talon_dxo,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered')
title('Talón');

figure(2)
%tittle('EDA measurement')
subplot(2,2,1);
plot(t_i,C_hallux_izq,'b');
hold on;
plot(t_i,eda_hallux_izq,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered');
title('Hallux');

subplot(2,2,2);
plot(t_i,C_ante_izq,'b');
hold on;
plot(t_i,eda_ante_izq,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered');
title('Antepie');

subplot(2,2,3);
plot(t_i,C_medio_izq,'b');
hold on;
plot(t_i,eda_medio_izq,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered')
title('Mediopie');

subplot(2,2,4);
plot(t_i,C_talon_izq,'b');
hold on;
plot(t_i,eda_talon_izq,'r');
hold off;
xlabel('Time(s)');
ylabel('Siemens (S)');
legend('Raw','Filtered')
title('Talón');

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


















