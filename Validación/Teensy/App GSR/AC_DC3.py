"""
Created on Wed Oct 16 16:14:18 2024

@author: juan
"""
import json
import numpy as np
import serial
import struct
import time
from datetime import datetime
import matplotlib.pyplot as plt
import tkinter
import threading
from matplotlib.animation import FuncAnimation

# Variables globales
running = True
t = []
readings_pwm = []
readings_dc = []
filename = ''
nombre_paciente = ''
scares = np.array([])

# Función para adquirir datos en un hilo separado
def LoopCalcetin():
    global filename
    global nombre_paciente
    nombre_paciente = cajaNombre.get()
    filename = "Resistencia_" + nombre_paciente + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json"
    loaded_list = leer_json(filename)

    print(" ENTRA A LOOP_CALCETÍN " + str(running))

    with open('dataPaciente.json', "r") as file:
        seekDT = json.load(file)
        puertoCOM = seekDT['Paciente'][0]['COM']
        puertoCOM = ('COM' + str(puertoCOM))

    ciclo = 0
    while running:
        # Comprobación del estado
        with open('dataPaciente.json', "r") as file:
            seekDT = json.load(file)
            estado = seekDT['Paciente'][0]['Estado']
        if estado != 1:
            break

        try:
            ser = serial.Serial(
                port=puertoCOM,
                baudrate=19200,
                parity=serial.PARITY_NONE,
                stopbits=serial.STOPBITS_ONE,
                bytesize=serial.EIGHTBITS,
                timeout=0)     
        except serial.SerialException as err:
            print("ERROR FLAG: " + str(err))
            with open('dataPaciente.json', "r") as file:
                filedata = json.load(file)
                filedata['Paciente'][0]['Estado'] = 2   
            with open('dataPaciente.json', "w") as jsonfile:
                json.dump(filedata, jsonfile, indent=2)

            write_msg("PUERTO COM INCORRECTO")
            break

        ser.flushInput()
        tiempo_inicial = time.time()

        # Duración de la prueba
        with open('dataPaciente.json', "r") as file:
            seekDT = json.load(file)
        duracion_test = seekDT['Paciente'][0]['Duracion Test']
        duracion_test = int(duracion_test)

        count = 0

        while time.time() - tiempo_inicial < duracion_test:
            tiempo = time.time()
            reading_pwm = ser.readline().decode().strip()
            reading_dc = ser.readline().decode().strip()
            if reading_pwm and reading_dc:
                t.append(tiempo - tiempo_inicial)
                readings_pwm.append(int(reading_pwm))
                readings_dc.append(int(reading_dc))
                write_json(t[-1], int(reading_pwm), int(reading_dc))  # Guardar en archivo JSON

            ser.flushInput()
            time.sleep(0.0001)  # Ajustar el tiempo de espera si es necesario

            # Comprobar el estado
            with open('dataPaciente.json', "r") as file:
                seekDT = json.load(file)
                estado = seekDT['Paciente'][0]['Estado']
            if estado != 1:
                ser.close()
                break

        ser.close()
        ciclo = 1

        # Finalización del proceso
        with open('dataPaciente.json', "r") as file:
            filedata = json.load(file)
            filedata['Paciente'][0]['Estado'] = 0   
        with open('dataPaciente.json', "w") as jsonfile:
            json.dump(filedata, jsonfile, indent=2)

    print("  --- FLAG ---")

def plot_rt():
    plt.figure("Real-Time")
    plt.clf()
    plt.subplot(2, 1, 1)
    plt.title("Lectura GSR - AC")
    plt.plot(t, readings_pwm, label='PWM', color='blue')
    plt.xlabel("Tiempo (s)")
    plt.ylabel("Lectura PWM")
    plt.legend()

    plt.subplot(2, 1, 2)
    plt.title("Lectura GSR - DC")
    plt.plot(t, readings_dc, label='DC', color='green')
    plt.xlabel("Tiempo (s)")
    plt.ylabel("Lectura DC")
    plt.legend()
    plt.pause(0.001)  # Evitar que la ventana se congele

def update_plot(frame):
    plot_rt()

def start_thread():
    # Iniciar el hilo de adquisición de datos
    threading.Thread(target=LoopCalcetin, daemon=True).start()

def fin_proceso():
    global running
    running = False

# Funciones de lectura y escritura de JSON
def write_json(timestamp, reading_pwm, reading_dc):
    global filename

    data_mat = [timestamp, reading_pwm, reading_dc]
    data_list = []

    if os.path.isfile(filename):
        with open(filename, 'r') as json_file:
            data_list = json.load(json_file)

    data_list.append(data_mat)

    with open(filename, 'w') as json_file:
        json.dump(data_list, json_file)

def leer_json(filename):
    try:
        with open(filename, 'r') as file:
            data = json.load(file)
        return data
    except FileNotFoundError:
        print("Archivo no encontrado: " + filename)
        return []

# Configura tu ventana aquí
ventana = tkinter.Tk()
cajaNombre = tkinter.Entry(ventana)
cajaNombre.pack()

# Botones para iniciar y finalizar
botonStart = tkinter.Button(ventana, text="Iniciar", command=start_thread)
botonStart.pack()

botonEnd = tkinter.Button(ventana, text="Finalizar", command=fin_proceso)
botonEnd.pack()

# Configurar la gráfica animada
ani = FuncAnimation(plt.gcf(), update_plot, interval=100)

# Iniciar el bucle principal de la interfaz
ventana.mainloop()





