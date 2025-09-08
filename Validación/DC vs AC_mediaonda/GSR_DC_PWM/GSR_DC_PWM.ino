#include <Arduino.h>
#include <ArduinoBLE.h>

int pwm_pin1 = 11;
int pwm_pin2 = 10;
int pwm_pin3 = 9;
int pwm_pin4 = 8;

// Pines para las entradas analógicas
const int pin_analogico1 = A1;
const int pin_analogico2 = A2;
const int pin_analogico3 = A3;
const int pin_analogico4 = A4;

BLEService dataService("19b10000-e8f2-537e-4f6c-d104768a1214");
BLECharacteristic dataCharacteristic("19b10003-e8f2-537e-4f6c-d104768a1214", BLERead | BLENotify, 16);

bool ledEncendido = false;

void setup() {
  Serial.begin(9600);

  //Low Charging Current
  pinMode (P0_13, OUTPUT);

  pinMode(pwm_pin1, OUTPUT);
  //digitalWrite(pwm_pin1, HIGH);

  pinMode(pwm_pin2, OUTPUT);
  //digitalWrite(pwm_pin2, HIGH);
  
  pinMode(pwm_pin3, OUTPUT);
  digitalWrite(pwm_pin3, HIGH);

  pinMode(pwm_pin4, OUTPUT);
  digitalWrite(pwm_pin4, HIGH);

  BLE.setDeviceName("EDA");
  BLE.setLocalName("EDA");

  // Configurar pines como entradas analógicas
  pinMode(pin_analogico1, INPUT);
  pinMode(pin_analogico2, INPUT);
  pinMode(pin_analogico3, INPUT);
  pinMode(pin_analogico4, INPUT);

  //while (!Serial);

  if (!BLE.begin()) {
    Serial.println("No se pudo inicializar BLE");
    while (1);
  }

  BLE.setAdvertisedService(dataService);
  dataService.addCharacteristic(dataCharacteristic);
  BLE.addService(dataService);

  //dataResponseCharacteristic.writeValue("90");
  BLE.advertise();
  Serial.println("BLE iniciado. Esperando conexiones");

  ledEncendido = true;
}

void loop() {

  analogWrite(pwm_pin1, 128);
  analogWrite(pwm_pin2, 128);
  digitalWrite(P0_13, HIGH);

  BLEDevice central = BLE.central();
  
  int lectura1 = analogRead(pin_analogico1);
  int lectura2 = analogRead(pin_analogico2);
  int lectura3 = analogRead(pin_analogico3);
  int lectura4 = analogRead(pin_analogico4);

  uint8_t dataToSend[8]; // Cambiado a 8 bytes
  dataToSend[0] = lowByte(lectura1);
  dataToSend[1] = highByte(lectura1);
  dataToSend[2] = lowByte(lectura2);
  dataToSend[3] = highByte(lectura2);
  dataToSend[4] = lowByte(lectura3);
  dataToSend[5] = highByte(lectura3);
  dataToSend[6] = lowByte(lectura4);
  dataToSend[7] = highByte(lectura4);

  // Enviar los datos a través de BLE
  dataCharacteristic.writeValue(dataToSend, 8);

  // Imprimir los valores por el puerto serial
  //Serial.print("Valores: ");
  Serial.println(lectura1);
  //Serial.print(", ");
  Serial.println(lectura2);
  //Serial.print(", ");
  Serial.println(lectura3);
  //Serial.print(", ");
  Serial.println(lectura4);

  delay(50);

}