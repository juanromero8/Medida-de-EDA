clear all; close all; clc;
%%
fileID = fopen('Shimmer3-9D95_Sebas_Der.bin', 'r');


% Verificar si el archivo se abrió correctamente
if fileID == -1
    error('No se pudo abrir el archivo.');
end

% Leer todos los datos como números de tipo double
data = fread(fileID, 'double');

% Cerrar el archivo
fclose(fileID);

% Obtener la longitud del vector de datos
n = length(data);

% Inicializar los vectores
vector1 = []; % Primer vector
vector2 = []; % Segundo vector
vector3 = []; % Tercer vector
vector4 = []; % Cuarto vector

% Asignar los elementos a cada vector según el patrón
for i = 1:4:n
    if i <= n
        vector1 = [vector1; data(i)];
    end
    if i+1 <= n
        vector2 = [vector2; data(i+1)];
    end
    if i+2 <= n
        vector3 = [vector3; data(i+2)];
    end
    if i+3 <= n
        vector4 = [vector4; data(i+3)];
    end
end

fs = 1/mean(diff(vector1));


vector3_multiplicado = vector3 * 1e3;
eda_Shimmer = 1./vector3_multiplicado;
eda_Shimmer_smooth = smoothdata(eda_Shimmer,'rlowess','SmoothingFactor',0.3);

fc = 0.1;  % Frecuencia de corte (1 Hz)

% Filtrar la señal de EDA usando un filtro pasa-bajas
eda_Shimmer_smooth = lowpass(eda_Shimmer_smooth, fc, fs);

t = (0:length(eda_Shimmer_smooth )-1)/fs;

% Realizar la Transformada de Fourier (FFT)
N = length(eda_Shimmer_smooth );     % Número de puntos de la señal
T = mean(diff(t));              % Paso de tiempo (asumiendo muestreo uniforme)
fs = 1 / T; 
Y = fft(eda_Shimmer_smooth );        % FFT de la señal EDA en AC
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
plot(t, eda_Shimmer_smooth , 'LineWidth', 1.5);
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


% figure(1)
% plot(eda_Shimmer);
% hold on
% title('Señal EDA Shimmer');
% xlabel('Muestra');
% ylabel('EDA (µS)');