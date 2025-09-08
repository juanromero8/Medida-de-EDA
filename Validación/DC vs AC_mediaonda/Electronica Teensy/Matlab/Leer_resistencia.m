clear all; close all; clc;
%% Leer datos de resistencia
delimiterIn = ',';
headerlinesIn = 0;

% data = importdata('Medida bruta\Resistencia_20241022-10_29_12_AM.txt',delimiterIn,headerlinesIn); % Medida en bruto

% data = importdata('Resistencia_20241021-01_42_42_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Resistencia_20241021-01_59_12_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Resistencia_20241021-02_20_45_PM.txt',delimiterIn,headerlinesIn);
% data = importdata('Resistencia_20241021-03_44_48_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
%data = importdata('Resistencia_20241021-03_57_42_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Resistencia_20241021-04_54_05_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Daniel\AC_DC_2\Resistencia_20241022-10_29_12_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Juan
data = importdata('Juan\AC_DC_2\dxo_Resistencia_20241021-04_54_05_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Juan\AC_DC_2\izq_Resistencia_20241021-04_59_03_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Juan\AC_DC_2\dxo_Resistencia_20241022-11_34_42_AM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Juan\AC_DC_2\izq_Resistencia_20241022-11_42_47_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Daniel
% data = importdata('Daniel\AC_DC_2\dxo_Resistencia_20241022-10_39_25_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Daniel\AC_DC_2\izq_Resistencia_20241022-10_47_53_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Sebas
% data = importdata('Sebas\AC_DC_2\dxo_Resistencia_20241022-11_14_43_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Sebas\AC_DC_2\izq_Resistencia_20241022-11_08_23_AM.txt',delimiterIn,headerlinesIn); % %Pie izq


t = data(:,1);
t = t - t(1);
ac = data(:,2);
res_ac = data(:,2);
res_dc = data(:,3);
freq = data(:,4);

fs = 1/mean(diff(t));
F = round(fs);

% window_size = 21; % Tamaño de la ventana deslizante (debe ser un número impar)
% polynomial_order = 3; % Orden del polinomio, generalmente se usa 2 o 3
% res_ac = sgolayfilt(res_ac, polynomial_order, window_size);
% res_ac = smoothdata(res_ac,'movmean','SmoothingFactor',1);

figure(1);
subplot(2,1,1);
plot(t,res_ac,'b');
title('AC');
xlabel('Time (s)');
ylabel('Resistencia (Ω)');
subplot(2,1,2);
plot(t,res_dc,'b');
title('DC');
xlabel('Time (s)');
ylabel('Resistencia (Ω)');




% filter_ac = lowpass(res_ac,0.07,F);
% res_ac = lowpass(ac,0.55,F);
% res_dc = highpass(res_dc,0.55,F);

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_ac_conv = (res_ac*V_ali)/1023;
res_dc_conv = (res_dc*V_ali)/1023;

%% Filtro media móvil y valor de resistencia de la piel
vent = 20;
res_ac_filtro = (filtro_movil(res_ac_conv, vent))';
res_dc_filtro = (filtro_movil(res_dc_conv, vent))';


% Valor resistencia de la piel
RO = 3000000;
G = 2;

Rskin1 = (res_ac_filtro(:,1) * RO) ./ ((V_ali * G) - res_ac_filtro(:,1));
Rskin2 = (res_dc_filtro(:,1) * RO) ./ ((V_ali * G) - res_dc_filtro(:,1));

res_dc_conv2 = (res_dc_conv(:,1) * RO) ./ ((V_ali * G) - res_dc_conv(:,1));
Cond = 1 ./ res_dc_conv2(:,1);

Rskin11 = smoothdata(Rskin1,'sgolay','SmoothingFactor',0.1);
Rskin22 = smoothdata(Rskin2,'sgolay','SmoothingFactor',0.1);


figure(2);
subplot(2,1,1);
plot(t,Rskin1,'b');
title('AC');
xlabel('Time (s)');
ylabel('Resistencia (Ω)');
subplot(2,1,2);
plot(t,Rskin2,'b');
title('DC');
xlabel('Time (s)');
ylabel('Resistencia (Ω)');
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
Cskin1 = 1 ./ Rskin11(:,1);
Cskin2 = 1 ./ Rskin22(:,1);

%Conductancia media
Cskin1_mean = sum(Cskin1(:,1)) / length(Cskin1);
Cskin2_mean = sum(Cskin2(:,1)) / length(Cskin2);

% Cskin11 = smoothdata(Cskin1,'sgolay','SmoothingFactor',0.15);
% Cskin22 = smoothdata(Cskin2,'sgolay','SmoothingFactor',0.15);

figure(3)
subplot(2,1,1);
plot(t,Cskin1,'b');
title('AC');
xlabel('Time (s)');
ylabel('EDA (µS)');
subplot(2,1,2);
plot(t,Cskin2,'b');
title('DC');
xlabel('Time (s)');
ylabel('EDA (µS)');
xlabel('Time (s)');
ylabel('EDA (µS)');

% plot(t,res_dc1_filtro)

%% Grafica filtro de media movil
tt = t(F*98:F*200);

figure(4)
plot(tt-tt(1),Cond(F*98:F*200),'b');
hold on;
plot(tt-tt(1),Cskin2(F*98:F*200),'r');
hold off;
xlim([0 102.5])
title('EDA Signal');
xlabel('Time (s)');
ylabel('EDA (µS)');
xlabel('Time (s)');
legend('Original Signal','Filtered Signal');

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








