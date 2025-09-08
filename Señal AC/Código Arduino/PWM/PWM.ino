//int pwm_pin_1 = 5;
//
//// Pines para las entradas analógicas
//int reading1;
////#define debug Serial // Usar el puerto serie estándar
////#define debug SerialUSB 
//
//void setup() {
//  Serial.begin(115200);
//  //debug.begin(19200);
//  //debug.begin(115200);
//  
//  delay(150);
//  analogWriteFrequency(pwm_pin_1, 10);
//  analogWriteResolution(5);
//  analogWrite(pwm_pin_1, 15);
//  analogReadResolution(10);
//}
//
//void loop() {
//
//  reading1 = analogRead(2);
//  // Imprimir los valores por el puerto serial
//  //Serial.print("Valores: "); 
//  Serial.println(reading1);
//
//  //debug.println(reading1);
//  delay(100);
//
//}

#include <ADC.h> // Librería para control del ADC

ADC *adc = new ADC(); // Crear objeto ADC

void setup() {
  Serial.begin(115200);
  
  delay(150);
  analogWriteFrequency(5, 100); // Pin PWM 5 y la frecuencia de la señal
  analogWriteResolution(10);  // Resolución del PWM
  analogWrite(5, 512); 

  //analogWriteFrequency(5, 2); 
  //analogWriteResolution(5);
  //analogWrite(5, 15);
  
  analogReadResolution(10); // Configurar resolución de 10 bits

  // Configuración avanzada del ADC
  adc->adc0->setConversionSpeed(ADC_CONVERSION_SPEED::HIGH_SPEED); 
  adc->adc0->setSamplingSpeed(ADC_SAMPLING_SPEED::VERY_HIGH_SPEED);

  // Si usas otro ADC, también puedes configurarlo:
  adc->adc1->setConversionSpeed(ADC_CONVERSION_SPEED::HIGH_SPEED);
  adc->adc1->setSamplingSpeed(ADC_SAMPLING_SPEED::VERY_HIGH_SPEED);
}

void loop() {
  int reading1 = adc->adc0->analogRead(A2);  // Asegurar lectura del ADC correcto

  Serial.println(reading1);
  delay(5);
}
