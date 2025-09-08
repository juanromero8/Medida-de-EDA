import tkinter
import numpy as np
import time
import threading
import serial
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation
from datetime import datetime
import matplotlib.animation as animation

# Inicialización de listas para el tiempo y las lecturas de EDA
t = []
EDA = [[], []]  # EDA[0] para AC y EDA[1] para DC
data1 = []
data2 = []
tt = []

# Configuración de la gráfica
fig = plt.figure(figsize=(10, 10))
plt.ion()
fig.tight_layout()

# Subgráficos para las lecturas AC y DC
ac = fig.add_subplot(221)
ac.set_title('Lectura AC')
# hl1, = ac.plot([], [], 'r')
hl1, = ac.plot(t, EDA[0], 'r')

dc = fig.add_subplot(212)
dc.set_title('Lectura DC')
#hl2, = dc.plot([], [], 'b')
hl2, = dc.plot(t, EDA[1], 'b')

# Configuración del puerto serial
puertoCOM = 'COM8'
ser = serial.Serial(port=puertoCOM, baudrate=19200, parity=serial.PARITY_NONE,
                    stopbits=serial.STOPBITS_ONE, bytesize=serial.EIGHTBITS, timeout=0)
ser.flushInput()

# Duración del test
duracion_test = 60
t_start = time.time()



# plt.show()

# p1.join()

# Función para adquirir datos en un hilo separado
def medida(EDA, ser, duracion_test, t_start):
    while time.time() - t_start < duracion_test:
        tiempo = time.time()
        try:
            # Lectura de datos del puerto serial
            reading_ac = ser.readline().decode().strip()
            reading_dc = ser.readline().decode().strip()

            # Verificamos si los datos son números válidos y separamos múltiples valores
            if reading_ac and reading_dc:
                # Intentamos convertir los valores en números flotantes
                try:
                    reading_ac = float(reading_ac)
                    reading_dc = float(reading_dc)
                    
                    data1.append(reading_ac)
                    data2.append(reading_dc)
                    tt.append(tiempo-t_start)
                    
                    

                    # Agregar los datos a las listas
                    t.append(tiempo-t_start)
                    EDA[0].append(reading_ac)
                    EDA[1].append(reading_dc)
                     
                    
                    #animation.FuncAnimation(fig, grafica, fargs=(hl1, hl2, EDA, t), interval = 50, blit=False)

                    # Limitar el número de puntos en la gráfica para mantener el rendimiento
                    if len(t) > 100:
                        t.pop(0)
                        EDA[0].pop(0)
                        EDA[1].pop(0)

                    # Actualizar la gráfica
                    #update_plot()
                    

                except ValueError:
                    # En caso de que los datos no puedan convertirse en flotantes
                    print(f"Datos no válidos recibidos: {reading_ac}, {reading_dc}")

            time.sleep(0.0001)  # Controlar la velocidad de adquisición
        

        except Exception as e:
            print(f"Error al leer del puerto serial: {e}")
        
        print(len(data1))
        
        # p2 = threading.Thread(target=txt, args=(tt, data1, data2))
        # p2.start()
        
        # for i in range(len(data1)):
        #             write_txt(tt[i], data1[i], data2[i])
        #             file.close()
    
    
        
        

# Función para actualizar la gráfica
def update_plot():
    hl1.set_data(t, EDA[0])
    hl2.set_data(t, EDA[1])

    # Reescalar las gráficas
    ac.relim()
    ac.autoscale_view()
    dc.relim()
    dc.autoscale_view()

    # Dibujar la gráfica actualizada
    fig.canvas.draw()
    #fig.canvas.flush_events()

# Función para iniciar el hilo de adquisición de datos
# def start_thread():
#     hilo = threading.Thread(target=medida)
#     hilo.daemon = True
#     hilo.start()

def txt(tt, data1, data2,):
    for i in range(len(data1)):
            write_txt(tt[i], data1[i], data2[i])
    file.close()


def write_txt(v, w, x):
    file.write(str(v) + "," + str(w) + "," + str(x) + "\n")

file = open("Resistencia_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".txt","w")


# Iniciar el proceso de adquisición y visualización
# start_thread()

# Mantener la ventana de la gráfica abierta
#plt.show()
#plt.show(block=True)


def grafica(num, hl1, hl2, EDA, t):
    dx1 = np.array(range(len(EDA[0])))
    dy1 = np.array(EDA[0]) 
    
    dx2 = np.array(range(len(EDA[1])))
    dy2 = np.array(EDA[1]) 
    
    ac.relim()
    ac.autoscale_view()
    dc.relim()
    dc.autoscale_view()
    
    hl1.set_data(dx1,dy1)
    hl2.set_data(dx2,dy2)  
    
    return hl1, hl2


#grafica_ani = animation.FuncAnimation(fig, grafica, fargs=(hl1, hl2, EDA, t), interval = 50, blit=False)
p1 = threading.Thread(target=medida, args=(EDA, ser, duracion_test, t_start))
p1.start()
fig.canvas.draw() 
p1.join()


            
               
            
        