// Simple DAC sine wave test on Teensy 3.6

//float t = 0.0;
//float twopi = 3.141592654 * 2;
////float t_variant = 0.00099;  //Se define una frecuencia por defecto a 10 Hz
//float t_variant =  0.0001429;  //Se define una frecuencia por defecto a 10 Hz
//
//void setup() {
//  Serial.begin(9600); //Define la velocidad de comunicación
//  analogWriteResolution(12); //Resolución de salida analógica 
//  
//}
//
//void loop() {
//  
//  
//  float val = sin(t) * 2048.0 + 2048.0;  //La funcion seno de cada muestra obtenida aplicando un escalamiento a un valor entero
//  analogWrite(A22, (int)val);            // Imprime el resultado obtenido de la muestra en el pin analógico
//  t = t + t_variant;                     // Siguiente muestra
//  if (t > twopi)                         //Si se cumple el periodo, se resetea la variable
//  {
//    t = 0; 
//  }
//  
//}


// Generación de onda senoidal en el DAC del Teensy 3.6
//
//#define DAC_PIN A14 // Pin DAC del Teensy 3.2
//
//float t = 0.0;
//const float twopi = 3.141592654 * 2;
//const float freq = 20.0;  // Frecuencia deseada en Hz
//const int sampleRate = 1100; // Frecuencia de muestreo en Hz (debe ser >> 2*freq)
//float t_variant; 
//
//void setup() {
//  Serial.begin(9600); // Inicializa la comunicación serie
//  analogWriteResolution(12); // Configura el DAC con 12 bits de resolución
//  
//  // Calcula el incremento de t para mantener la frecuencia deseada
//  t_variant = twopi * freq / sampleRate;
//}
//
//void loop() {
//  float val = sin(t) * 2047.0 + 2048.0;  // Escala la señal a 12 bits (0 - 4095)
//  analogWrite(DAC_PIN, (int)val);  // Escribe en el DAC
//  
//  t = t + t_variant; // Avanza a la siguiente muestra
//  if (t > twopi) { 
//    t = 0; // Reinicia el periodo de la onda
//  }
//
//  delayMicroseconds(1000000 / sampleRate); // Mantiene la frecuencia de muestreo
//}


//#define DAC_PIN A14 // Pin DAC del Teensy 3.2
//
//float t = 0.0;
//const float twopi = 3.141592654 * 2;
//const float freq = 20.0;  // Frecuencia deseada en Hz
//const int sampleRate = 1100; // Frecuencia de muestreo en Hz (debe ser >> 2*freq)
//float t_variant; 
//
//const float amplitude = 1.65;  // Amplitud de la señal (1.65V)
//const float offset = 1.65;     // Desplazamiento para centrar la señal en 1.65V (equivalente a 0V para el DAC)
//
//// Pin para las entradas analógicas
//const int pin_analogico1 = A1;
//
//void setup() {
//  Serial.begin(9600); // Inicializa la comunicación serie
//
//  // Configurar pin como entradas analógicas
//  pinMode(pin_analogico1, INPUT);
//
//  analogWriteResolution(12); // Configura el DAC con 12 bits de resolución
//  
//  // Calcula el incremento de t para mantener la frecuencia deseada
//  t_variant = twopi * freq / sampleRate;
//}
//
//void loop() {
//  // Genera la señal sinusoidal, escala a 12 bits y desplaza al rango de 0V a 3.3V
//  float val = sin(t) * amplitude + offset;  // Señal entre 0V y 3.3V
//  
//  // Mapea la señal a valores entre 0 y 4095 (para el DAC de 12 bits)
//  int dacValue = map(val, 0.0, 3.3, 0, 1023);
//  
//  analogWrite(DAC_PIN, dacValue);  // Escribe en el DAC
//  
//  t = t + t_variant; // Avanza a la siguiente muestra
//  if (t > twopi) { 
//    t = 0; // Reinicia el periodo de la onda
//  }
//
//  delayMicroseconds(1000000 / sampleRate); // Mantiene la frecuencia de muestreo
//
//  int lectura1 = analogRead(pin_analogico1);
//  Serial.println(lectura1);
//  //delay(50);
//}


#define DAC_PIN A14  // Pin DAC del Teensy 3.2
#include <elapsedMillis.h>

const float twopi = 3.141592654 * 2;
const float freq = 30; // Frecuencia de la señal de excitación (Hz)
//const float freq = 100000;
const int sampleRateDAC = 1100; // Tasa de muestreo para el DAC (Hz)
const int sampleRateADC = 20;   // Tasa de muestreo del ADC (Hz)
const float amplitude = 1.65;   // Amplitud de la señal (1.65V)
const float offset = 1.65;      // Para centrar la señal en 1.65V
const int pin_analogico1 = A1;  // Pin de lectura analógica

float t = 0.0; // Tiempo en segundos

elapsedMicros timerDAC;
elapsedMillis timerADC;

void setup() {
  Serial.begin(115200);
  pinMode(pin_analogico1, INPUT);
  analogWriteResolution(12);  // Configurar DAC a 12 bits
  analogReadResolution(12);   // Configurar ADC a 12 bits
  //analogReadAveraging(20);    // Promediar 16 muestras para reducir ruido
}

void loop() {
  // Generación de la señal (1100 Hz)
  if (timerDAC >= (1000000 / sampleRateDAC)) { // Cada 909 µs
    timerDAC = 0;  // Reinicia el timer

    // Genera la señal sinusoidal
    float val = sin(t * twopi * freq) * amplitude + offset; // Señal entre 0 y 3.3V

    // Convierte a valor de 12 bits para el DAC
    int dacValue = int((val / 3.3) * 4095);
    analogWrite(DAC_PIN, dacValue);

    // Avanza el tiempo
    t += 1.0 / sampleRateDAC; // Avance en segundos
  }

  // Lectura del pin analógico (20 Hz, cada 50 ms)
  if (timerADC >= 50) { // 50 ms = 20 Hz
    timerADC = 0; // Reinicia el timer

    int lectura1 = analogRead(pin_analogico1);
    Serial.println(lectura1);
    //delay(50);
    
  }
}
