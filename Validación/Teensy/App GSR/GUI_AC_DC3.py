import time
import threading
import serial
from datetime import datetime
from queue import Queue

# Inicialización de la cola para almacenar los datos
data_queue = Queue()

# Configuración del puerto serial
puertoCOM = 'COM8'
ser = serial.Serial(port=puertoCOM, baudrate=19200, parity=serial.PARITY_NONE,
                    stopbits=serial.STOPBITS_ONE, bytesize=serial.EIGHTBITS, timeout=0)
ser.flushInput()

# Duración del test en segundos
duracion_test = 10
t_start = time.time()

# Función para adquirir datos desde el puerto serial
def medida(ser, duracion_test, t_start):
    while time.time() - t_start < duracion_test:
        tiempo = time.time()
        try:
            # Lectura de datos del puerto serial
            reading_ac = ser.readline().decode().strip()
            reading_dc = ser.readline().decode().strip()

            # Verificamos si los datos son números válidos y separamos múltiples valores
            if reading_ac and reading_dc:
                try:
                    reading_ac = float(reading_ac)
                    reading_dc = float(reading_dc)
                    
                    # Agregar los datos a la cola
                    data_queue.put((tiempo - t_start, reading_ac, reading_dc))

                except ValueError:
                    print(f"Datos no válidos recibidos: {reading_ac}, {reading_dc}")

            time.sleep(0.0001)  # Controlar la velocidad de adquisición

        except Exception as e:
            print(f"Error al leer del puerto serial: {e}")

# Función para escribir los datos en el archivo
def guardar_datos(file):
    while True:
        if not data_queue.empty():
            # Obtener los datos de la cola
            v, w, x = data_queue.get()
            file.write(f"{v},{w},{x}\n")
        time.sleep(0.1)  # Controlar la velocidad de escritura

# Abrir el archivo de texto para escribir los datos
file = open("Resistencia_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".txt", "w")

# Iniciar el hilo de adquisición de datos
p1 = threading.Thread(target=medida, args=(ser, duracion_test, t_start))
p1.start()

# Iniciar el hilo para guardar los datos en el archivo
p2 = threading.Thread(target=guardar_datos, args=(file,))
p2.daemon = True  # Para asegurar que el hilo de escritura se detenga cuando finalice el programa
p2.start()

# Esperar a que finalice la adquisición de datos
p1.join()

# Cerrar el archivo al final
file.close()
