% Define your signal or function in the time domain 
t = linspace(0, 2*pi, 1000);  % Time vector 
x = sin(2*pi*5*t) + 1i*cos(2*pi*10*t);  % Example signal with both real and imaginary components 

% Compute the Fourier transform 
X = fft(x); 

% Take the real and imaginary parts of the Fourier transform 
X_real = real(X); 
X_imag = imag(X); 

% Plot the real and imaginary parts 
figure; 
subplot(3,1,1); 
plot(t, x); 

subplot(3,1,2); 
plot(t, X_real); 
xlabel('Time'); 
ylabel('Real part'); 
title('Real part of Fourier Transform'); 

subplot(3,1,3); 
plot(t, X_imag); 
xlabel('Time'); 
ylabel('Imaginary part'); 
title('Imaginary part of Fourier Transform'); 