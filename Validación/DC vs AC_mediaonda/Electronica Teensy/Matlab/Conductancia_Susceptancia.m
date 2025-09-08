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

%Sebas sujeto 1
% data = importdata('Sebas\AC_DC_2\dxo_Resistencia_20241022-11_14_43_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Sebas\AC_DC_2\izq_Resistencia_20241022-11_08_23_AM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Sebas\AC_DC_2\dxo2_Resistencia_20241023-11_44_11_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Sebas\AC_DC_2\izq2_Resistencia_20241023-11_49_38_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Daniel sujeto 2
% data = importdata('Daniel\AC_DC_2\dxo_Resistencia_20241022-10_39_25_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Daniel\AC_DC_2\izq_Resistencia_20241022-10_47_53_AM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Daniel\AC_DC_2\dxo2_Resistencia_20241023-11_31_51_AM.txt',delimiterIn,headerlinesIn); % %Pie dxo
% data = importdata('Daniel\AC_DC_2\izq2_Resistencia_20241023-11_37_51_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

%Juan sujeto 3
% data = importdata('Juan\AC_DC_2\dxo_Resistencia_20241021-04_54_05_PM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Juan\AC_DC_2\izq_Resistencia_20241021-04_59_03_PM.txt',delimiterIn,headerlinesIn); % %Pie izq
% data = importdata('Juan\AC_DC_2\dxo_Resistencia_20241022-11_34_42_AM.txt',delimiterIn,headerlinesIn); %Pie dxo
% data = importdata('Juan\AC_DC_2\izq_Resistencia_20241022-11_42_47_AM.txt',delimiterIn,headerlinesIn); % %Pie izq

t = data(:,1);
t = t - t(1);
fs = 1/mean(diff(t));
F = round(fs);
t = t(1:4780);
ac = data(:,2);
res_ac = data(:,2);
res_ac = res_ac(1:4780);
res_dc = data(:,3);
res_dc = res_dc(1:4780);
freq = data(:,4);
freq = freq(1:4780);



% window_size = 21; % Tamaño de la ventana deslizante (debe ser un número impar)
% polynomial_order = 3; % Orden del polinomio, generalmente se usa 2 o 3
% res_ac = sgolayfilt(res_ac, polynomial_order, window_size);
% res_ac = smoothdata(res_ac,'movmean','SmoothingFactor',1);

figure(1);
subplot(2,1,1);
plot(t,res_ac,'b');
xlim([0, max(t)])
title('Impedance');
xlabel('Time (s)');
ylabel('Impedance');
subplot(2,1,2);
plot(t,res_dc,'b');
xlim([0, max(t)])
title('Resistance');
xlabel('Time (s)');
ylabel('Resistance');

%% Conversión digital-analógico
V_ali = 3.3;
%Valor Vo leído del sensor
res_ac_conv = (res_ac*V_ali)/1023;
res_dc_conv = (res_dc*V_ali)/1023;

%% Filtro media móvil y valor de resistencia de la piel
vent = 20;
res_ac_filtro = (filtro_movil(res_ac_conv, 20))';
res_dc_filtro = (filtro_movil(res_dc_conv, 20))';

% Valor resistencia de la piel
RO = 3000000;
Ga = 2;

Rskin1 = (res_ac_filtro(:,1) * RO) ./ ((V_ali * Ga) - res_ac_filtro(:,1));
Rskin2 = (res_dc_filtro(:,1) * RO) ./ ((V_ali * Ga) - res_dc_filtro(:,1));

Rskin11 = smoothdata(Rskin1,'sgolay','SmoothingFactor',0.15);
Rskin22 = smoothdata(Rskin2,'sgolay','SmoothingFactor',0.05);
% 
% Rskin11 = smoothdata(Rskin1,'sgolay','SmoothingFactor',0.4);
% Rskin22 = smoothdata(Rskin2,'sgolay','SmoothingFactor',0.2);

figure(2);
subplot(2,1,1);
plot(t,Rskin11,'b');
xlim([0, max(t)])
title('Impedance');
xlabel('Time (s)');
ylabel('Impedance (Ω)');
subplot(2,1,2);
plot(t,Rskin22,'b');
xlim([0, max(t)])
title('Resistance');
xlabel('Time (s)');
ylabel('Resistance (Ω)');


%% SEÑAL AC
%Admitancia
Cskin1 = 1 ./ Rskin11(:,1);
Cskin1_mean = sum(Cskin1(:,1)) / length(Cskin1);
% Reactancia capacitiva
C = 0.149e-6;
% C = 1e-6;
Xc = 1./(2*pi*freq*C);

% Resistencia 
R = sqrt((Rskin11.^2) - (Xc.^2));

% Conductancia
G = R ./ ((R.^2) + (Xc.^2));

% Susceptancia
B = Xc ./ ((Xc.^2) + (R.^2));

% Crear la figura
figure(3)
plot(t, G, 'b');
hold on;
plot(t, B, 'r');

% freq = freq((1:(F*240)));

% Mostrar la primera frecuencia (15 Hz) al inicio de la gráfica
text(t(1), max(G) + 0.6e-6, sprintf('%.0f Hz', freq(1)), ...
    'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', 'k');

% Detectar cambios en la frecuencia y dibujar líneas verticales y etiquetas
for i = 2:length(freq)
    if freq(i) ~= freq(i-1)
        % Dibujar la línea vertical en el punto de cambio de frecuencia
        xline(t(i), '--k', 'LineWidth', 1);  
        
        % Mostrar el valor de la frecuencia al inicio del nuevo intervalo
        text(t(i), max(G) + 0.6e-6, sprintf('%.0f Hz', freq(i)), ...
            'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', 'k');
    end
end

% Configuración de la gráfica
title('Conductance and Susceptance');
xlabel('Time (s)');
ylabel('Siemens (S)');
xlim([0, max(t)])
ylim([-0.5e-6, max(G) + 1e-6]);  % Ajustar el límite superior para hacer espacio para las etiquetas
yline(0)
legend('Conductance (G)', 'Susceptance (B)');

hold off;



% figure(4);
% subplot(2,1,1);
% plot(t,Rskin11,'b');
% title('AC');
% xlabel('Time (s)');
% ylabel('Impedancia (Ω)');
% subplot(2,1,2);
% plot(t,Rskin22,'b');
% title('DC');
% xlabel('Time (s)');
% ylabel('Resistencia (Ω)');


%% Señal DC
Cskin2 = 1 ./ Rskin22(:,1);
Cskin2_mean = sum(Cskin2(:,1)) / length(Cskin2);

figure(5);
subplot(2,1,1);
plot(t,Cskin1,'b');
xlim([0, max(t)])
title('Admittance');
xlabel('Time (s)');
ylabel('Admittance (S)');
subplot(2,1,2);
plot(t,Cskin2,'b');
xlim([0, max(t)])
title('Conductance');
xlabel('Time (s)');
ylabel('Conductance (S)');

%% Conductancia AC - DC
ac_dc = G - Cskin2;
figure(6);
plot(t,G,'b');
hold on;
plot(t,Cskin2,'r');
hold on;
color1 = [237, 177, 32] / 255;
color2 = [119, 172, 48] / 255;
plot(t,ac_dc,'Color',color1);
hold on;
plot(t,B,'Color',color2);
hold off;
ylim([-0.5e-6, max(G) + 0.5e-6]);
xlim([0, max(t)])
yline(0)
title('Conductance and Susceptance');
xlabel('Time (s)');
ylabel('Siemens (S)');
legend('Conductance AC', 'Conductance DC','Conductance (AC-DC)','Susceptance');

%% Impedancia 
figure(7);
plot(t,Rskin11,'b');
hold on;
plot(t,R,'r--');
plot(t,Xc,'Color',color2);
ylim([-0.5e5, max(Rskin11) + 0.5e5]);
xlim([0, max(t)])
yline(0)
title('Impedance');
xlabel('Time (s)');
ylabel('Ohms (Ω)');
legend('Impedance', 'Resistance','Reactance');

%% Filtro de media móvil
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
