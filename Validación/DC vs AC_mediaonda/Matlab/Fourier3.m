clear all; close all; clc;
%%
% Leer_resistencia;
DC_AC;
t = t;
% eda_signal_ac = Cskin3;
eda_signal_ac = eda_dc2;
% fs = fs;
eda_signal = eda_dc2;
fc = 0.1; %Frecuencia de corte, filtro pasa-bajo
% eda_signal = lowpass(eda_signal_ac,fc,fs);


t = (0:length(eda_signal)-1)/fs; % Vector de tiempo basado en la longitud de tu señal

% Realizar la Transformada de Fourier (FFT)
N = length(eda_signal);     % Número de puntos de la señal
T = mean(diff(t));              % Paso de tiempo (asumiendo muestreo uniforme)
fs = 1 / T; 
Y = fft(eda_signal);        % FFT de la señal EDA en AC
P2 = abs(Y / N);               % Magnitud de la FFT
P1 = P2(1:floor(N/2)+1);              % Mantener solo la mitad positiva de la FFT
P1(2:end-1) = 2 * P1(2:end-1); % Ajuste de amplitud de los componentes

% Vector de frecuencias
% f = 10*fs;
f = fs * (0:(floor(N/2))) / N;

% Extraer las partes real e imaginaria de la FFT
Re_Y = real(Y);
Im_Y = imag(Y);

% Magnitud de la parte real (Conductancia)
Re_P1 = abs(Re_Y(1:floor(N/2)+1));
Re_P1(2:end-1) = 2 * Re_P1(2:end-1);

% Magnitud de la parte imaginaria (Susceptancia)
Im_P1 = abs(Im_Y(1:floor(N/2)+1));
Im_P1(2:end-1) = 2 * Im_P1(2:end-1);

% Graficar la señal EDA en el dominio del tiempo
figure;
subplot(3,1,1);
plot(t, eda_signal_ac, 'LineWidth', 1.5);
xlabel('Tiempo (s)');
ylabel('Amplitud (EDA)');
title('Señal EDA en el Dominio del Tiempo');
grid on;

% Graficar la magnitud de la FFT (Conductancia y Susceptancia combinadas)
subplot(3,1,2);
plot(f, P1, 'LineWidth', 1.5);
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');
title('Transformada de Fourier de la Señal EDA');
xlim([0 0.2]);
grid on;

% Graficar las partes Real e Imaginaria de la FFT
subplot(3,1,3);
plot(f, Re_P1/N, 'b', 'LineWidth', 1.5); hold on;
plot(f, Im_P1/N, 'r', 'LineWidth', 1.5);
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');
title('Conductancia y Susceptancia de la Señal EDA');
legend('Conductancia (Re)', 'Susceptancia (Im)');
xlim([0 0.2]);
grid on;
hold off;

% Calcular los valores en frecuencia de 0 Hz
conductancia_DC = Re_P1(1)/N;   % Conductancia en DC (0 Hz)
susceptancia_DC = Im_P1(2)/N;   % Susceptancia en DC (0 Hz), debería ser 0

% Mostrar los valores
disp(['Conductancia (0 Hz): ', num2str(conductancia_DC)]);
disp(['Susceptancia (0 Hz): ', num2str(susceptancia_DC)]);

%%
% Parámetros
% DC_AC;
% t = t;
% % eda_signal_ac = Cskin3;
% eda_signal_ac = eda_ac1;
% fs = fs;
% 
% % Aplicar la Transformada de Fourier
% N = length(eda_signal_ac);
% f = (0:N-1) * (fs/N); % Vector de frecuencia
% EDA_fft = abs(fft(eda_signal_ac) / N); % Magnitud normalizada
% 
% % Mantener solo la mitad positiva
% P1 = EDA_fft(1:N/2+1);
% P1(2:end-1) = 2 * P1(2:end-1); % Ajustar amplitud
% 
% % Graficar la Transformada de Fourier
% figure;
% plot(f(1:N/2+1), P1);
% xlabel('Frecuencia (Hz)');
% ylabel('Magnitud');
% title('Transformada de Fourier de la Señal de EDA');
% grid on;
% 
% % Identificar Conductancia y Susceptancia
% conductance = P1(1); % Valor en 0 Hz
% susceptance = P1(2:end); % Valores de susceptancia en frecuencias mayores
% 
% disp(['Conductancia (frecuencia 0 Hz): ', num2str(conductance)]);
% disp(['Susceptancia (frecuencias superiores): ', num2str(susceptance(1:5))]); % Primeros 5 valores de susceptancia


