clear all; close all; clc;
%% Leer datos de resistencia
delimiterIn = ',';
headerlinesIn = 0;
data = importdata('Resistencia_20241018-10_44_57_AM.txt',delimiterIn,headerlinesIn);

t = data(:,1);
t = t - t(1);
res_dc1 = data(:,2);
res_dc2 = data(:,3);
res_ac1 = data(:,4);
res_ac2 = data(:,5);

fs = 1/mean(diff(t));
F = round(fs);

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_dc1_conv = (res_dc1*V_ali)/1023;
res_dc2_conv = (res_dc2*V_ali)/1023;
res_ac1_conv = (res_ac1*V_ali)/1023;
res_ac2_conv = (res_ac2*V_ali)/1023;

%% Filtro media móvil y valor de resistencia de la piel
vent = 20;
res_dc1_filtro = (filtro_movil(res_dc1_conv, vent))';
res_dc2_filtro = (filtro_movil(res_dc2_conv, vent))';
res_ac1_filtro = (filtro_movil(res_ac1_conv, vent))';
res_ac2_filtro = (filtro_movil(res_ac2_conv, vent))';

% Valor resistencia de la piel
RO = 3000000;
G = 2;

Rskin1 = (res_dc1_filtro(:,1) * RO) ./ ((V_ali * G) - res_dc1_filtro(:,1));
Rskin2 = (res_dc2_filtro(:,1) * RO) ./ ((V_ali * G) - res_dc2_filtro(:,1));
Rskin3 = (res_ac1_filtro(:,1) * RO) ./ ((V_ali * G) - res_ac1_filtro(:,1));
Rskin4 = (res_ac2_filtro(:,1) * RO) ./ ((V_ali * G) - res_ac2_filtro(:,1));

% figure(1);
% subplot(2,2,1);
% plot(t,Rskin1,'b');
% title('DC 1');
% xlabel('Time (s)');
% ylabel('Resistencia (Ω)');
% subplot(2,2,2);
% plot(t,Rskin2,'b');
% title('DC 2');
% xlabel('Time (s)');
% ylabel('Resistencia (Ω)');
% subplot(2,2,3);
% plot(t,Rskin3,'b');
% title('AC 1');
% xlabel('Time (s)');
% ylabel('Resistencia (Ω)');
% subplot(2,2,4);
% plot(t,Rskin4,'b');
% title('AC 2');
% xlabel('Time (s)');
% ylabel('Resistencia (Ω)');

%% Conductancia
Cskin1 = 1 ./ Rskin1(:,1);
Cskin2 = 1 ./ Rskin2(:,1);
Cskin3 = 1 ./ Rskin3(:,1);
Cskin4 = 1 ./ Rskin4(:,1);

%Conductancia media
Cskin1_mean = sum(Cskin1(:,1)) / length(Cskin1);
Cskin2_mean = sum(Cskin2(:,1)) / length(Cskin2);
Cskin3_mean = sum(Cskin3(:,1)) / length(Cskin3);
Cskin4_mean = sum(Cskin4(:,1)) / length(Cskin4);

figure(2)
subplot(2,2,1);
plot(t,Cskin1,'b');
title('DC 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,2);
plot(t,Cskin2,'b');
title('DC 2');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,3);
plot(t,Cskin3,'b');
title('AC 1');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,2,4);
plot(t,Cskin4,'b');
title('AC 2');
xlabel('Time (s)');
ylabel('EDA (µS)');

% plot(t,res_dc1_filtro)

function yout = filtro_movil(y, vent)
    yout = zeros(1, length(y)); % Inicializar salida
    temp_vent = vent; % Ventana temporal

    for i = 1:length(y)
        if i > length(y) - vent
            temp_vent = length(y) - i + 1; % Ajustar ventana al final
        end

        % Calcular la media de los elementos dentro de la ventana
        yout(i) = sum(y(i:i + temp_vent - 1)) / length(y(i:i + temp_vent - 1));
    end
end








