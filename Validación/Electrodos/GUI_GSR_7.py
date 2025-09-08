import time
import asyncio
import struct
import threading
import tkinter as tk
import matplotlib.pyplot as plt
from matplotlib.backends.backend_tkagg import FigureCanvasTkAgg
import matplotlib.animation as animation
from bleak import BleakClient
import numpy as np
import json
from datetime import datetime
from PIL import ImageTk, Image
#from tkinter import Tk, Label

# Inicializar listas para almacenar los datos de los sensores y el tiempo
t = []
GSR = [[], [], [], []]  # Se inicializan con listas vacías
tt = []
data1 = []
data2 = []
data3 = []
data4 = []
#datos = []

GSRR = [[], [], [], []] 

adquisicion_activa = False
client = None #Referencia global al cliente BLE
# Inicializar las variables last_Cskin
# last_Cskin11 = None
# last_Cskin22 = None
# last_Cskin33 = None
# last_Cskin44 = None

last_Cskins = [None] * 4

# Crear la figura y los subplots
fig, ((ax1, ax2), (ax3, ax4)) = plt.subplots(2, 2)
fig.tight_layout()
#fig = plt.figure(figsize=(7,7))

# Crear las líneas de la gráfica y asignarlas a las variables hl1, hl2, hl3, hl4
hl1, = ax1.plot(t, GSRR[0])
hl2, = ax2.plot(t, GSRR[1])
hl3, = ax3.plot(t, GSRR[2])
hl4, = ax4.plot(t, GSRR[3])

# Configurar los títulos de los subplots
ax1.set_title('Hallux')
ax2.set_title('Antepie')
ax3.set_title('Mediopie')
ax4.set_title('Talón')

# UUID del servicio y la característica BLE
SERVICE_UUID = "19B10000-E8F2-537E-4F6C-D104768A1214"
CHARACTERISTIC_UUID = "19B10003-E8F2-537E-4F6C-D104768A1214"

tiempo_inicial = time.time()

# Función para manejar los datos recibidos por BLE
async def handle_data(sender, data):
    #global adquisicion_activa, last_Cskin11, last_Cskin22, last_Cskin33, last_Cskin44  # Acceder a la variable global
    global adquisicion_activa, last_Cskins

    # Interpretar los datos como enteros sin signo de 16 bits
    valorSensor1 = struct.unpack('<H', data[0:2])[0]
    valorSensor2 = struct.unpack('<H', data[2:4])[0]
    valorSensor3 = struct.unpack('<H', data[4:6])[0]
    valorSensor4 = struct.unpack('<H', data[6:8])[0]

    data1.append(valorSensor1)
    data2.append(valorSensor2)
    data3.append(valorSensor3)
    data4.append(valorSensor4)
    
    # Agregar los valores a las listas GSR y t
    GSR[0].append(valorSensor1)
    GSR[1].append(valorSensor2)
    GSR[2].append(valorSensor3)
    GSR[3].append(valorSensor4)
    
    tiempo_actual = time.time()
    dif_tiempo = tiempo_actual - tiempo_inicial
    t.append(dif_tiempo)  # Agregar el tiempo actual
    tt.append(dif_tiempo) 

    RO = 3000000
    #G = 3.49
    G = 2
    V_ali = 3.3
    
    for i in range(4):  # Iterar sobre los sensores
        try:
            # GSR_i = (GSR[i][-1] * V_ali) / 1023.0 
            GSR_i = (GSR[i][-1] * V_ali) / 4095.0 
            Rskin_i = (GSR_i * RO) / ((V_ali * G) - GSR_i)
            Cskin_i = 1 / Rskin_i
            if Cskin_i != 0:
                last_Cskins[i] = Cskin_i  # Actualizar el último valor válido
            else:
                if last_Cskins[i] is not None:
                    Cskin_i = last_Cskins[i]  # Usar el último valor válido si el nuevo es cero
        except ZeroDivisionError:
            if last_Cskins[i] is not None:
                Cskin_i = last_Cskins[i]  # Usar el último valor válido si hay un error de división por cero
        GSRR[i].append(float(Cskin_i))
    
    
    if len(GSRR[0]) > 200:
        for i in range(4):
            GSRR[i].pop(0)
        t.pop(0)

    # Actualizar la gráfica
    update_plot()

    # Imprimir los valores
    # print(f"Sensor 1: {valorSensor1}")
    # print(f"Sensor 2: {valorSensor2}")
    # print(f"Sensor 3: {valorSensor3}")
    # print(f"Sensor 4: {valorSensor4}")

    # Verificar si la adquisición está activa
    if not adquisicion_activa:
        
        return

    await asyncio.sleep(0.0001)

# Función para iniciar el bucle de eventos de BLE
async def run_ble():
    global client
    async with BleakClient("50:12:A6:A9:0A:01") as client:
    #async with BleakClient("A6:93:B4:F9:5C:C8") as client:
        await client.start_notify(CHARACTERISTIC_UUID, handle_data)
        #print(f"Esperando datos de los sensores...")

        while not detener_adquisicion_event.is_set():  # Verificamos el estado del evento de detención
            await asyncio.sleep(0.0001) 
    
    conductancia(tt, data1, data2, data3, data4)

def conductancia(tt, data1, data2, data3, data4):
    data11 = np.asarray(data1)
    data22 = np.asarray(data2)
    data33 = np.asarray(data3)
    data44 = np.asarray(data4)
    t1 = np.asarray(tt)
    
    #openfiles()
    for i in range(len(data1)):
            write_txt(tt[i], int(data1[i]), int(data2[i]), int(data3[i]), int(data4[i]))  

    file.close()
    #print(len(data1))
    
    t1 = t1.reshape([len(t1),1])
    data11 = data11.reshape([len(data11),1])
    data22 = data22.reshape([len(data22),1])
    data33 = data33.reshape([len(data33),1])
    data44 = data44.reshape([len(data44),1])
    
    data = np.array((t1))
    data = np.array((data, data11, data22, data33, data44))
    data_list = data.tolist()
    # print(len(t1))
    # print(len(data11))
    # print(len(data22))
    # print(len(data33))
    # print(len(data44))
    #data = np.array((t1))
    data = np.array((t1, data11, data22, data33, data44))
    data_list = data.tolist()
    
    with open("Prueba Paciente/Resistencia_" + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json","w") as outfile:
        json.dump(data_list, outfile)
    
    with open("Prueba Paciente/Resistencia_" + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json","r") as infile:
        loaded_mat = json.load(infile)
    
    loaded_array = np.asarray(loaded_mat)
    
    t_load = loaded_array[0,:]
    data1_load = loaded_array[1,:]
    data2_load = loaded_array[2,:]
    data3_load = loaded_array[3,:]
    data4_load = loaded_array[4,:]
    
    #Valor de tensión Vo leído
    V_ali = 3.3
    data1_conv = (data1_load*V_ali)/4095.0 
    data2_conv = (data2_load*V_ali)/4095.0 
    data3_conv = (data3_load*V_ali)/4095.0 
    data4_conv = (data4_load*V_ali)/4095.0 
    # data1_conv = (data1_load*V_ali)/1023.0 
    # data2_conv = (data2_load*V_ali)/1023.0 
    # data3_conv = (data3_load*V_ali)/1023.0 
    # data4_conv = (data4_load*V_ali)/1023.0 
    
    #Filtro de media móvil
    def filtro_movil(y, vent):
        yout = np.zeros(len(y))
        temp_vent = vent
        for i in range(len(y)):
            if(i > len(y) - vent - 1):
                temp_vent = len(y) - i
            media = sum(y[i:i+temp_vent])*1.0/len(y[i:i+temp_vent])
            yout[i] = media
        return yout
    
    vent = 20
    
    data1_filtro = filtro_movil(data1_conv, vent)
    data2_filtro = filtro_movil(data2_conv, vent)
    data3_filtro = filtro_movil(data3_conv, vent)
    data4_filtro = filtro_movil(data4_conv, vent)
    
    #Valor de resistencia de la piel Rskin
        #Ganancia del amplificador 3.49 
    RO = 3000000
    #G = 3.49
    G = 2
    Rskin1 = (data1_filtro * RO) / ((V_ali * G) - data1_filtro)
    Rskin2 = (data2_filtro * RO) / ((V_ali * G) - data2_filtro)
    Rskin3 = (data3_filtro * RO) / ((V_ali * G) - data3_filtro)
    Rskin4 = (data4_filtro * RO) / ((V_ali * G) - data4_filtro)
    
    #Valor de conductancia
    Cskin1 = 1 / Rskin1
    Cskin2 = 1 / Rskin2
    Cskin3 = 1 / Rskin3
    Cskin4 = 1 / Rskin4
    
    #Conductancia media
    Cskin1_mean = sum(Cskin1) / len(Cskin1)
    Cskin2_mean = sum(Cskin2) / len(Cskin2)
    Cskin3_mean = sum(Cskin3) / len(Cskin3)
    Cskin4_mean = sum(Cskin4) / len(Cskin4)  
    
    Cskin1_mean_f = float(Cskin1_mean)
    Cskin2_mean_f = float(Cskin2_mean)
    Cskin3_mean_f = float(Cskin3_mean)
    Cskin4_mean_f = float(Cskin4_mean)  
   
    Cskin1_mean_text = "{:.3e}".format(Cskin1_mean_f)
    Cskin2_mean_text = "{:.3e}".format(Cskin2_mean_f)
    Cskin3_mean_text = "{:.3e}".format(Cskin3_mean_f)
    Cskin4_mean_text = "{:.3e}".format(Cskin4_mean_f)
    
    conductancia_value1.config(text=f"{Cskin1_mean_text} uS")
    conductancia_value2.config(text=f"{Cskin2_mean_text} uS")
    conductancia_value3.config(text=f"{Cskin3_mean_text} uS")
    conductancia_value4.config(text=f"{Cskin4_mean_text} uS")
        
    print(float(Cskin1_mean))
    print(float(Cskin2_mean))
    print(float(Cskin3_mean))
    print(float(Cskin4_mean))

    for i in range(len(Cskin1)):
        write_txt_conductancia(tt[i], float(Cskin1[i]), float(Cskin2[i]), float(Cskin3[i]), float(Cskin4[i]))
    file2.close()
    
    #grafica_conductancia(t_load, Cskin1, Cskin2, Cskin3, Cskin4)

#def grafica_conductancia(t_load, Cskin1, Cskin2, Cskin3, Cskin4):

    fig2 = plt.figure(figsize=(12,7))
    plt.ion()
    #plt.figure(2)
    axx1 = fig2.add_subplot(221)
    axx2 = fig2.add_subplot(222)
    axx3 = fig2.add_subplot(223)
    axx4 = fig2.add_subplot(224)
    axx1.plot(t_load, Cskin1)
    axx2.plot(t_load, Cskin2)
    axx3.plot(t_load, Cskin3)
    axx4.plot(t_load, Cskin4) 
    axx1.set_title('Hallux')
    axx2.set_title('Antepie')
    axx3.set_title('Mediopie')
    axx4.set_title('Talón')
    axx1.set_ylabel('Conductancia (uS)')
    axx2.set_ylabel('Conductancia (uS)')
    axx3.set_ylabel('Conductancia (uS)')
    axx4.set_ylabel('Conductancia (uS)')
    axx1.set_xlabel('Tiempo (segundos)')
    axx2.set_xlabel('Tiempo (segundos)')
    axx3.set_xlabel('Tiempo (segundos)')
    axx4.set_xlabel('Tiempo (segundos)')
    
    fig2.tight_layout() 
    plt.savefig("Prueba Paciente/Conductancia_" + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p")+ ".png")
    plt.close(fig2) 
    imagen = Image.open("Prueba Paciente/Conductancia_"  + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".png")
    imagen.show()

#Archivos txt
def write_txt(v, w, x, y, z):
    file.write(str(v) + "," + str(w) + "," + str(x) + "," + str(y) + "," + str(z) + "\n")

def write_txt_conductancia(v, w, x, y, z):
    file2.write(str(v) + "," + str(w) +  "," + str(x) + "," + str(y) +  "," + str(z) +"\n")

def openfiles(nombre_paciente_entry):
    global file 
    global file2
    #global nombre_paciente_entry
    #nombre_paciente = nombre_paciente_entry.get()
    file = open("Resistencia_" + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".txt","w")
    file2 = open("Conductancia_" + nombre_paciente_entry.get() + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".txt","w")

# Función para actualizar la gráfica   
def update_plot():
    hl1.set_data(t, GSRR[0])
    hl2.set_data(t, GSRR[1])
    hl3.set_data(t, GSRR[2])
    hl4.set_data(t, GSRR[3])
    ax1.relim()
    ax1.autoscale_view()
    ax2.relim()
    ax2.autoscale_view()
    ax3.relim()
    ax3.autoscale_view()
    ax4.relim()
    ax4.autoscale_view()
    fig.canvas.draw()

# Función para conectar y notificar al cliente BLE
async def connect_and_notify():  
    global client
    if client is None:
        #print("El cliente BLE no ha sido inicializado correctamente.")
        return

    try:
        await client.connect()
        await client.start_notify(CHARACTERISTIC_UUID, handle_data)
        print(f"Esperando datos de los sensores...")
    except Exception as e:
        print(f"Error al conectar y notificar al cliente BLE: {e}")

# Función para desconectar el cliente BLE
async def disconnect_client():
    global client
    #if client is not None:
    await client.stop_notify(CHARACTERISTIC_UUID)
    await client.disconnect()
    print("Cliente BLE desconectado.")
        #client = None
    
# Función para iniciar el hilo de BLE
def start_ble_thread():
    asyncio.set_event_loop(asyncio.new_event_loop())
    asyncio.get_event_loop().run_until_complete(run_ble())

# Función para iniciar la interfaz gráfica de Tkinter
def start_tkinter():
    global detener_adquisicion_event
    detener_adquisicion_event = threading.Event() 

    # Crear la ventana de Tkinter
    root = tk.Tk()
    root.geometry("1000x800")
    root.title("Medida de conductancia de la piel")
    font_titulo = ("Arial", 20, 'bold')
    etiqueta = tk.Label(root, text = "Medida de conductancia de la piel", font = font_titulo)
    etiqueta.pack(side = tk.TOP)
    
    # Agregar el gráfico a la ventana
    canvas = FigureCanvasTkAgg(fig, master=root)
    canvas.get_tk_widget().pack(side=tk.TOP, fill=tk.BOTH, expand=True)
    canvas.draw()
    
    # Función para iniciar la adquisición de datos
    async def start_acquisition():      
        global adquisicion_activa, tiempo_inicial, client
        nombre_paciente = nombre_paciente_entry.get()
        if nombre_paciente.strip() =="":
            print("Ingresar el nombre del paciente.")
            #error_message.set("Ingresar el nombre del paciente")
        else:
            #error_message.set("")
            adquisicion_activa = True
            tiempo_inicial = time.time()
            print("Iniciando adquisición de datos...")
            # Iniciar el hilo de BLE
            ble_thread = threading.Thread(target=start_ble_thread)
            ble_thread.start()
            await connect_and_notify()
            openfiles(nombre_paciente_entry)
            #return

    # Función para detener la adquisición de datos
    def stop_acquisition():
        detener_adquisicion_event.set()
    
    # Agregar campo de entrada de texto para el nombre del paciente
    global nombre_paciente_entry#, error_message
    font_sub = ("Arial", 12, 'bold')
    font_sub2 = ("Arial", 10, 'bold')

    top_frame = tk.Frame(root)
    top_frame.pack(side=tk.TOP, padx=10, pady=10)
    
    nombre_paciente_label = tk.Label(top_frame, text="Nombre del paciente:", font = font_sub)
    nombre_paciente_label.pack(side=tk.LEFT)#, padx=10, pady=10)
    nombre_paciente_entry = tk.Entry(top_frame)
    nombre_paciente_entry.pack(side=tk.LEFT, padx=10)#, pady=10)
    
    # Botón de inicio
    start_button = tk.Button(top_frame, text="Iniciar", font = font_sub, command=lambda: asyncio.run(start_acquisition()))
    start_button.pack(side=tk.LEFT, padx=10)#, pady=10)

    # Botón de detención
    stop_button = tk.Button(top_frame, text="Detener", font = font_sub, command=stop_acquisition)
    stop_button.pack(side=tk.LEFT, padx=10)#, pady=10)
        
    # Crear el marco para los elementos inferiores (etiquetas de conductancia)
    bottom_frame = tk.Frame(root)
    bottom_frame.pack(side=tk.TOP, padx=10, pady=10)

    # Agregar etiquetas para mostrar los resultados de conductancia media
    global conductancia_value1, conductancia_value2, conductancia_value3, conductancia_value4
    conductancia_label1 = tk.Label(bottom_frame, text="Hallux:", font = font_sub2)
    conductancia_label1.pack(side=tk.LEFT, padx=10)
    conductancia_value1 = tk.Label(bottom_frame, text="0.0 uS")
    conductancia_value1.pack(side=tk.LEFT, padx=10)

    conductancia_label2 = tk.Label(bottom_frame, text="Antepie:", font = font_sub2)
    conductancia_label2.pack(side=tk.LEFT, padx=10)
    conductancia_value2 = tk.Label(bottom_frame, text="0.0 uS")
    conductancia_value2.pack(side=tk.LEFT, padx=10)

    conductancia_label3 = tk.Label(bottom_frame, text="Mediopie:", font = font_sub2)
    conductancia_label3.pack(side=tk.LEFT, padx=10)
    conductancia_value3 = tk.Label(bottom_frame, text="0.0 uS")
    conductancia_value3.pack(side=tk.LEFT, padx=10)

    conductancia_label4 = tk.Label(bottom_frame, text="Talón:", font = font_sub2)
    conductancia_label4.pack(side=tk.LEFT, padx=10)
    conductancia_value4 = tk.Label(bottom_frame, text="0.0 uS")
    conductancia_value4.pack(side=tk.LEFT, padx=10)
    
    # Ejecutar la ventana de Tkinter
    root.mainloop()

# Iniciar la aplicación
start_tkinter()