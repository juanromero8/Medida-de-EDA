import time
import threading
import serial
from datetime import datetime
from queue import Queue
import matplotlib.pyplot as plt
import matplotlib.animation as animation

# Colas para almacenar los datos
data_queue = Queue(maxsize=1000)  # Cola para almacenar los datos leídos
plot_queue = Queue(maxsize=200)   # Cola separada para la visualización de la gráfica

# Configuración del puerto serial
puertoCOM = 'COM9'
ser = serial.Serial(port=puertoCOM, baudrate=19200, parity=serial.PARITY_NONE,
                    stopbits=serial.STOPBITS_ONE, bytesize=serial.EIGHTBITS, timeout=1)
ser.flushInput()

# Duración del test en segundos
duracion_test = 210
t_start = time.time()

# Inicialización de listas para graficar
t_plot = []
ac_data_plot = []
dc_data_plot = []

# Configuración de la figura y ejes para la gráfica
fig, (ac_plot, dc_plot) = plt.subplots(2, 1)
ac_plot.set_title('Lectura AC')
dc_plot.set_title('Lectura DC')
line_ac, = ac_plot.plot([], [], 'b', label="AC")
line_dc, = dc_plot.plot([], [], 'b', label="DC")

# Función para adquirir datos desde el puerto serial
def adquirir_datos(ser, duracion_test, t_start):
    while time.time() - t_start < duracion_test:
        tiempo = time.time()
        try:
            # Leer una línea completa desde el puerto serial
            line = ser.readline().decode().strip()

            # Dividir la línea si tiene ambos datos separados por una coma
            data = line.split(',')

            if len(data) == 3:
                reading_ac, reading_dc, freq = data

                # Verificamos si los datos son números válidos
                try:
                    reading_ac = int(reading_ac)
                    reading_dc = int(reading_dc)
                    freq = int(freq)

                    # Colocar los datos en la cola para guardarlos
                    if not data_queue.full():
                        data_queue.put((tiempo - t_start, reading_ac, reading_dc, freq))
                    
                    # Colocar los datos en la cola para visualización
                    if not plot_queue.full():
                        plot_queue.put((tiempo - t_start, reading_ac, reading_dc))

                except ValueError:
                    print(f"Datos no válidos recibidos: {reading_ac}, {reading_dc}, {freq}")

            time.sleep(0.01)  # Reducir la velocidad de adquisición si es necesario

        except Exception as e:
            print(f"Error al leer del puerto serial: {e}")

# Función para guardar los datos en el archivo
def guardar_datos(file):
    while True:
        if not data_queue.empty():
            # Obtener los datos de la cola
            v, w, x, freq = data_queue.get()
            file.write(f"{v},{w},{x},{freq}\n")
            
        time.sleep(0.01)  # Reducir el tiempo entre escrituras para evitar sobrecargar
            

# Función para actualizar la gráfica en tiempo real
def actualizar_grafica(frame):
    global t_plot, ac_data_plot, dc_data_plot  # Variables separadas para la gráfica

    # Obtener los datos de la cola de visualización
    while not plot_queue.empty():
        tiempo, reading_ac, reading_dc = plot_queue.get()
        t_plot.append(tiempo)
        ac_data_plot.append(reading_ac)
        dc_data_plot.append(reading_dc)

    # Limitar la cantidad de puntos en la gráfica (mostrar solo los últimos 100)
    if len(t_plot) > 100:
        t_plot = t_plot[-100:]
        ac_data_plot = ac_data_plot[-100:]
        dc_data_plot = dc_data_plot[-100:]

    # Actualizar los datos de las líneas de la gráfica
    line_ac.set_data(t_plot, ac_data_plot)
    line_dc.set_data(t_plot, dc_data_plot)

    # Reescalar los ejes
    ac_plot.relim()
    ac_plot.autoscale_view()
    dc_plot.relim()
    dc_plot.autoscale_view()

    return line_ac, line_dc

# Abrir el archivo de texto para escribir los datos
file = open("Resistencia_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".txt", "w")

# Iniciar el hilo de adquisición de datos
hilo_adquisicion = threading.Thread(target=adquirir_datos, args=(ser, duracion_test, t_start))
hilo_adquisicion.start()

# Iniciar el hilo para guardar los datos en el archivo
hilo_guardado = threading.Thread(target=guardar_datos, args=(file,))
hilo_guardado.daemon = True  # Asegura que el hilo se detenga cuando finalice el programa
hilo_guardado.start()

# Configurar la animación de Matplotlib para graficar los datos en tiempo real
ani = animation.FuncAnimation(fig, actualizar_grafica, interval=50, blit=False)  

# Mostrar la gráfica
plt.show()

# Esperar a que finalice la adquisición de datos
hilo_adquisicion.join()

# Cerrar el archivo al final
file.close()