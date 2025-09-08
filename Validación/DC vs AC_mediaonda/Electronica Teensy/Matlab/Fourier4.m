clear all; close all; clc;
%%
% Leer_resistencia;
DC_AC;
t = t;
% eda_signal_ac = smoothdata(eda_dc1,'movmean','SmoothingFactor',0.05);
eda_signal_ac = eda_ac2;
eda_signal = eda_signal_ac;
mean_eda = mean(eda_signal_ac);
N = length(eda_signal);     % Número de puntos de la señal
T = mean(diff(t));          
fs = 1 / T; %Frecuencia de muestreo
t = (0:N-1)/fs; % Vector de tiempo basado en la longitud de tu señal

% Realizar la Transformada de Fourier (FFT)
Y = fft(eda_signal);        % FFT de la señal EDA en AC
Mag = abs(Y / N);           % Magnitud de la FFT
Pot = (abs(Y).^2)/N;        %Potencia de la FFT

% P2 = abs(Y);
% P1 = P2(1:floor(N/2)+1);       % Mantener solo la mitad positiva de la FFT
% P1(2:end-1) = 2 * P1(2:end-1); % Ajuste de amplitud de los componentes

% Vector de frecuencias
% f = 10*fs;
% f = fs * (0:(floor(N/2))) / N;
% f = (0:length(eda_signal)-1)
f = (0:N-1)*(fs/N);


% Extraer las partes real e imaginaria de la FFT
Re_Y = real(Y);
Im_Y = imag(Y);

Re_YY = abs(Re_Y/N);
Im_YY = abs(Im_Y/N);

% Magnitud de la parte real (Conductancia)
Re_P1 = abs(Re_Y(1:floor(N/2)+1));
Re_P1(2:end-1) = 2 * Re_P1(2:end-1);

% Magnitud de la parte imaginaria (Susceptancia)
Im_P1 = abs(Im_Y(1:floor(N/2)+1));
Im_P1(2:end-1) = 2 * Im_P1(2:end-1);

% Graficar la señal EDA en el dominio del tiempo
figure;
subplot(3,1,1);
plot(t, eda_signal, 'LineWidth', 1.5);
xlabel('Tiempo (s)');
ylabel('Amplitud (EDA)');
title('Señal EDA en el Dominio del Tiempo');
grid on;

% Graficar la magnitud de la FFT (Conductancia y Susceptancia combinadas)
subplot(3,1,2);
% plot(f, P1, 'LineWidth', 1.5);
plot(f, Mag, 'LineWidth', 1.5);
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');
title('Transformada de Fourier de la Señal EDA');
xlim([0 0.1]);
grid on;

% Graficar las partes Real e Imaginaria de la FFT
subplot(3,1,3);
plot(f, Re_YY, 'b', 'LineWidth', 1.5); hold on;
plot(f, Im_YY, 'r', 'LineWidth', 1.5);
xlabel('Frecuencia (Hz)');
ylabel('Magnitud');
title('Conductancia y Susceptancia de la Señal EDA');
legend('Conductancia (Re)', 'Susceptancia (Im)');
xlim([0 0.1]);
grid on;
hold off;

% subplot(4,1,4);
% plot(f, Pot, 'b', 'LineWidth', 1.5); 
% xlabel('Frecuencia (Hz)');
% ylabel('Magnitud');
% title('Potencia de la Señal EDA');
% % legend('Conductancia (Re)', 'Susceptancia (Im)');
% xlim([0 0.1]);
% grid on;
% hold off;

% Calcular los valores en frecuencia de 0 Hz
conductancia_DC = Re_YY(1);   % Conductancia en DC (0 Hz)
susceptancia_DC = Im_YY(2);   % Susceptancia en DC (0 Hz), debería ser 0

% Mostrar los valores
disp(['Conductancia (0 Hz): ', num2str(conductancia_DC)]);
disp(['Susceptancia (> 0 Hz): ', num2str(susceptancia_DC)]);