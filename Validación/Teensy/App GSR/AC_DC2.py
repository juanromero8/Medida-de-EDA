"""
Created on Wed Oct 20 11:12:18 2021

@author: juan
"""
import tkinter
from numpy.lib.function_base import append
import numpy as np
from tkinter import Message, messagebox
import time as time
import threading
import json
import matplotlib.pyplot as plt
import subprocess
from datetime import datetime
import serial
import struct
import os
from matplotlib.animation import FuncAnimation

#%% Functions paciente
def LoopCalcetin():
    
    #loaded_list_presion = leer_json_presion(filename2)
    global filename
    global nombre_paciente
    nombre_paciente = cajaNombre.get()
    filename = "Resistencia_" + nombre_paciente + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json"
    loaded_list = leer_json(filename)
    global running 
    global tiempo_inicial
    global t
    global vector_pwm
    global vector_dc
    global scares

    print(" ENTRA A LOOP_CALCETÍN " + str(running))

    with open('dataPaciente.json',"r") as file:
        seekDT = json.load(file)
        puertoCOM = seekDT['Paciente'][0]['COM']
        puertoCOM = ('COM' + str(puertoCOM))

    ciclo = 0
    while running:
        botonMarca = tkinter.Button(ventana, text = "Marca temporal", font = "Arial 12",  command = lambda: bMarca(filePaciente))
        botonMarca.place(x = 500, y = 100)
        botonEnd = tkinter.Button(ventana, text = "End", font = "Arial 13", command = fin_proceso)
        botonEnd.place(x = 575, y = 50)

        tiempo = time.time()
        print("Dentro del ciclo ")

        if ciclo == 0:
            with open('dataPaciente.json',"r") as file:
                filedata = json.load(file)
                opt = filedata['Paciente'][0]['Estado']
            if (opt != 1 and opt != 9):
                if opt == 0:
                    break
                opt = 9
                print("Error asignando opción")   
        else:
            opt = 9 

        if (opt == 0):
            continue

        if (opt == 9): # Exit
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
            with open('dataPaciente.json',"r") as file:
                filedata = json.load(file)
                filedata['Paciente'][0]['Estado'] = 2   
            with open('dataPaciente.json',"w") as jsonfile:
                json.dump(filedata, jsonfile,indent=2)

            write_msg("PUERTO COM INCORRECTO")
            break

        

        ser.flushInput()

        count = 0
        

        tiempo_inicial = time.time()

        with open('dataPaciente.json',"r") as file:
            seekDT = json.load(file)
        duracion_test = seekDT['Paciente'][0]['Duracion Test']
        duracion_test = int(duracion_test)

        men_tmp = opt * 10 + 1
        men = bytearray(struct.pack("d", men_tmp))

        while time.time() - tiempo_inicial < duracion_test:
            tiempo = time.time()
            reading_pwm = ser.readline().decode()
            reading_dc = ser.readline().decode()
            if reading_pwm != '' and reading_dc != '':
                t.append(tiempo - tiempo_inicial)
                x = int(reading_pwm)
                readings_pwm.append(x)
                y = int(reading_dc)
                readings_dc.append(y)
                plot_rt(t[count], int(reading_pwm), int(reading_dc))
                #write_json(t[count], int(reading_pwm), int(reading_dc))
                write_json(t[-1], int(reading_pwm), int(reading_dc))
                count = count + 1
            
         
            ser.flushInput()
            #time.sleep(0.0050)
            time.sleep(0.0001)

            with open('dataPaciente.json',"r") as file:
                seekDT = json.load(file)
                estado = seekDT['Paciente'][0]['Estado']
            if estado != 1:
                bStop()
                ser.close()
                break

        ser.close()

        men_tmp = opt * 10 + 2
        men = bytearray(struct.pack("d", men_tmp))

        
        scares = np.asarray(scares)

        s = 0

        t, vector_pwm, vector_dc = mostrar_datos(t, readings_pwm, readings_dc, scares, opt, -2)
        t = np.asarray(t)

        # if (s != 2):
        #     guardar_json(filename)
        guardar_json(filename)
        ciclo = 1
        with open('dataPaciente.json',"r") as file:
            filedata = json.load(file)
            filedata['Paciente'][0]['Estado'] = 0   
        with open('dataPaciente.json',"w") as jsonfile:
            json.dump(filedata, jsonfile,indent=2)
    
    print("  --- FLAG ---")

    volt = conv_voltaje(loaded_list)
    res = conv_res(volt)
    cond = conv_cond(res)

    print("Conductancia: "+ str(cond))

    with open('Saves/Conductancia.json', 'w') as file: 
        json.dump(cond, file,indent=2)
    bStop()

def mostrar_lista(loaded_list):
    cont = 0
    for lst in loaded_list:
        mostrar_datos(np.asarray(lst[0]), np.asarray(lst[1]), np.asarray(lst[2]), np.asarray(lst[3]), lst[4], cont)
        cont = cont + 1

#def mostrar_lista_presion(loaded_list_presion):
#    cont = 0
#    for lst in loaded_list_presion:
#        mostrar_datos_presion(np.asarray(lst[0]), np.asarray(lst[1]),lst[2], cont)
#        cont = cont +1


def conv_cond(loaded_list):
    conv_list = list()
    for lst in loaded_list:
        conv_mat = list()

        v1_load = np.asarray(lst[1])
        cond1 = 1 / v1_load

        v2_load = np.asarray(lst[2])
        cond2 = 1 / v2_load

        conv_mat.append(lst[0])
        conv_mat.append(cond1.tolist())
        conv_mat.append(cond2.tolist())
        conv_mat.append(lst[3])
        conv_mat.append(lst[4])

        conv_list.append(conv_mat)
    return conv_list

def conv_res(loaded_list):
    Vin = 3.3

    Rc = 3000000

    conv_list = list()
    for lst in loaded_list:
        conv_mat = list()

        v1_filt = np.asarray(lst[1])
        Rsk1 = v1_filt * Rc / ((3) * Vin - v1_filt)

        v2_filt = np.asarray(lst[2])
        Rsk2 = v2_filt * Rc / ((3) * Vin - v2_filt)

        conv_mat.append(lst[0])
        conv_mat.append(Rsk1.tolist())
        conv_mat.append(Rsk2.tolist())
        # conv_mat.append(lst[3])
        # conv_mat.append(lst[4])
        conv_list.append(conv_mat)
    return conv_list

def conv_voltaje(loaded_list):
    Valimentacion = 3.3
    ventana = 15

    conv_list = list()
    for lst in loaded_list:
        conv_mat = list()
        # t_load = np.asarray(lst[0])
        v1_load = np.asarray(lst[1])
        v1_conv = (v1_load * Valimentacion) / 1023.0
        v1_conv = filtro_med(v1_conv, ventana)
        v2_load = np.asarray(lst[2])
        v2_conv = (v2_load * Valimentacion) / 1023.0
        v2_conv = filtro_med(v2_conv, ventana)
        # sca = np.asarray(lst[3])
        # option = lst[4]
        conv_mat.append(lst[0])
        conv_mat.append(v1_conv.tolist())
        conv_mat.append(v2_conv.tolist())
        # conv_mat.append(lst[3])
        # conv_mat.append(lst[4])

        conv_list.append(conv_mat)
    return conv_list

def filtro_med(y, ventana):
    yout = np.zeros(len(y))
    temp_vent = ventana
    for i in range(len(y)):
        if (i > len(y) - ventana - 1):
            temp_vent = len(y) - i
        med = sum(y[i:i + temp_vent]) * 1.0 / len(y[i:i + temp_vent])
        yout[i] = med
    return yout

def guardar_json(filename):
    t.reshape([len(t), 1])
    vector_pwm.reshape([len(vector_pwm), 1])
    vector_dc.reshape([len(vector_dc), 1])
    scares.reshape([len(scares), 1])

    # data_mat = np.array((t, vector_pwm, vector_dc, scares))
    # data_mat = data_mat.tolist()
    # data_list.append(data_mat)
    data_mat = list()
    data_mat.append(t.tolist())
    data_mat.append(vector_pwm.tolist())
    data_mat.append(vector_dc.tolist())
    data_mat.append(scares.tolist())
    data_mat.append(opt)

    if os.path.isfile(filename):
        with open(filename, 'r') as infile:
            data_list = json.load(infile)
    else:
        data_list = list()
    data_list.append(data_mat)

    try:
        with open(filename, 'w') as outfile:
            json.dump(data_list, outfile, indent=2)
        print("Archivo JSON guardado correctamente.")
    except Exception as e:
        print(f"Error al guardar el archivo JSON: {e}")


def mostrar_datos(t, readings_pwm, readings_dc, scares, option, cont, unidades):
    opciones = ['', '1: Baseline.', '2: Juego 1.', '3: Juego 2. Dificultad 1', '4: Juego 2. Dificultad 2']

    Valimentacion = 3.3

    vector_pwm = np.asarray(readings_pwm)
    # vector_pwm = (vector_pwm * Valimentacion) / 1023.0

    vector_dc = np.asarray(readings_dc)
    # vector_dc = (vector_dc * Valimentacion) / 1023.0

    t = np.asarray(t)

    tiempo_final = time.time()

    count = len(t)
    tiempo_final = t[len(t) - 1]
    tiempo_inicial = t[0]
    fs = count / (tiempo_final - tiempo_inicial)

    print("Tiempo de ejecución: " + str(tiempo_final - tiempo_inicial))
    print("Número de muestras: " + str(len(t)))
    print("Frecuencia de muestreo: " + str(len(t) / (tiempo_final - tiempo_inicial)))

    plt.figure(str(cont) + ' ' + unidades + ' ' + opciones[option])
    plt.subplot(2, 1, 1)
    # plt.title("Lectura PWM")
    plt.title("Lectura GSR - AC")

    for i in scares:
        plt.axvline(t[i], 0, Valimentacion, color='r')

    plt.plot(t, vector_pwm)

    plt.subplot(2, 1, 2)
    plt.title("Lectura GSR - DC")

    for i in scares:
        plt.axvline(t[i], 0, Valimentacion, color='r')

    plt.plot(t, vector_dc)

    return t, vector_pwm, vector_dc

def mostrar_datos(t, readings_pwm, readings_dc, scares, option, cont):
    opciones = ['', '1: Baseline.', '2: Juego 1.', '3: Juego 2. Dificultad 1', '4: Juego 2. Dificultad 2']

    Valimentacion = 3.3

    vector_pwm = np.asarray(readings_pwm)
    # vector_pwm = (vector_pwm * Valimentacion) / 1023.0

    vector_dc = np.asarray(readings_dc)
    # vector_dc = (vector_dc * Valimentacion) / 1023.0

    t = np.asarray(t)

    tiempo_final = time.time()

    count = len(t)
    tiempo_final = t[len(t) - 1]
    tiempo_inicial = t[0]
    fs = count / (tiempo_final - tiempo_inicial)

    print("Tiempo de ejecución: " + str(tiempo_final - tiempo_inicial))
    print("Número de muestras: " + str(len(t)))
    print("Frecuencia de muestreo: " + str(len(t) / (tiempo_final - tiempo_inicial)))

    plt.figure(str(cont) + '   ' + opciones[option])
    plt.subplot(2, 1, 1)
    # plt.title("Lectura PWM")
    plt.title("Lectura GSR - AC")


    for i in scares:
        plt.axvline(t[i], 0, Valimentacion, color='r')

    plt.plot(t, vector_pwm)

    plt.subplot(2, 1, 2)
    plt.title("Lectura GSR - DC")

    for i in scares:
        plt.axvline(t[i], 0, Valimentacion, color='r')

    plt.plot(t, vector_dc)
    plt.show()
    return t, vector_pwm, vector_dc

def execute_program(name):
    commandlist = (name + ' > salida_del_comando.log').split(' ')
    subprocess.call(commandlist, shell=True)

def plot_rt(x, y, z):
    plt.ion()
    plt.figure(1)
    plt.subplot(211)
    plt.plot(x, y, 'r.')
    plt.title("Lectura GSR - AC")
    plt.subplot(212)
    # plt.cla()
    plt.plot(x, z, 'b.')
    plt.title("Lectura GSR - DC")
    # plt.show()
    plt.pause(0.00010)

def write_json(x, y, z):
    data_gsr = np.array([x, y, z]).tolist()
    with open('data_gsr.json', 'w') as outfile:
        json.dump(data_gsr, outfile,indent=2)


def leer_json(filename):
    try:
        with open(filename, "r") as infile:
            loaded_list = json.load(infile)
    except FileNotFoundError:
        loaded_list = []
    con = 0
    for lst in loaded_list:
        t_load = np.asarray(lst[0])
        v1_load = np.asarray(lst[1])
        v2_load = np.asarray(lst[2])
        sca = np.asarray(lst[3])
        option = lst[4]

        # mostrar_datos(t_load, v1_load, v2_load, sca, option, con)
        con = con + 1
    return loaded_list

# FUNCIONES GUI

def write_json_paciente(nombre, edad, sexo,filePaciente,duracion_test,notas,COM):
    # data = np.array([nombre, edad, sexo, capCogn, prueba]).tolist()
    print("ENTRA A WRITE JSON")
    data = {}
    data['Paciente'] = []
    data['Paciente'].append({
        'Nombre': nombre,
        'Edad': edad,
        'Sexo': sexo,
        'Notas': notas,
        'Duracion Test': duracion_test,
        'MarcaTemp': [],
        'COM': COM,
        'Estado': 1
    })
    with open(filePaciente, 'w') as file: 
        json.dump(data, file,indent=2)
     

def bMarca(filePaciente):
    global cont
    cont = cont + 1
    tiempo = time.time()
    global tpac
    global tiempo_inicial
    tpac.append(tiempo - tiempo_inicial)
    #tp = str(tiempo - tiempo_inicial)
    print("Almacena marca temporal " + str(tpac))
    with open(filePaciente,"r") as file:
        filedata = json.load(file)
    filedata['Paciente'][0]['MarcaTemp'] = tpac   
    with open(filePaciente,"w") as jsonfile:
        json.dump(filedata, jsonfile,indent=2)

def bPlay(filePaciente):
    # Lee los valores ingresados en cajas de texto
    global nombre 
    nombre = cajaNombre.get()
    global edad 
    edad = cajaEdad.get()
    global sexo
    sexo = cajaSexo.get()
    global duracion_test
    duracion_test = cajadTest.get()
    if duracion_test == "":
        duracion_test = 5
    global notas
    notas = cajaNotas.get()
    global puerto
    puerto = cajaCOM.get()
    global anuncio
    global running
    if puerto == "":
        print("Inicializar Puerto COM")
        write_msg("Inicializar Puerto COM")
        #anuncio = "Inicializar Puerto COM"
    else:
        if running == False:
            # Inicializa el tiempo
            running = True
            global tiempo_inicial 
            tiempo_inicial= time.time()
            write_json_paciente(nombre, edad, sexo, filePaciente, duracion_test, notas, puerto)        
            write_msg("Tomando lectura " + str(duracion_test) + " segs")
            LoopCalcetin()
            #t1.start() 
       
def bStop():
    print("PROCESO FINALIZADO")
    global running
    running = False
    global tpac
    tpac = []
    global cont 
    cont = 0
    write_msg("Toma de datos finalizada")

def write_msg(texto):
    global etqWar
    etqWar.configure(text=texto)
    #label.configure(text=texto)

def fin_proceso():
    print(" Entra fin de proceso ")
    with open('dataPaciente.json',"r") as file:
        filedata = json.load(file)
        filedata['Paciente'][0]['Estado'] = 9   
    with open('dataPaciente.json',"w") as jsonfile:
        json.dump(filedata, jsonfile,indent=2)
    bStop()


#%% Archivo donde se guardarán los datos del paciente y ventana GUI:
filePaciente = 'dataPaciente.json'
#filename = 'GSR.json'
#filename = "Resistencia_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json"
#filename = "Resistencia_" + nombre_paciente + "_" + datetime.now().strftime("%Y%m%d-%I_%M_%S_%p") + ".json"
#filename = f"Resistencia_{nombre}_{datetime.now().strftime('%Y%m%d-%I_%M_%S_%p')}.json"
#loaded_list = leer_json(filename)

# GUI
ventana = tkinter.Tk()
ventana.geometry("700x400")
nombre_paciente = ""
tiempo_inicial = time.time()
nombre = ""
edad = ""
sexo = ""
notas = ""
puerto = 0
anuncio = ""
running = False
tpac = []
cont = 0
duracion_test = 5

readings_pwm = []
readings_dc = []
t = []
vector_pwm = []
vector_dc = []
scares = []
opt = 1



#global cajaNombre

# Título
etiqueta = tkinter.Label(ventana, text = "Humedad en el pie", font= "Arial 20")
etiqueta.pack(side = tkinter.TOP)
#etiqueta.grid(row=2, column=5)

# Botones
botonPlay = tkinter.Button(ventana, text = "Play", font = "Arial 13", command = lambda: bPlay(filePaciente))
botonPlay.place(x = 500, y = 50)

etqWar = tkinter.Label(ventana, text = anuncio, font = "Arial 12")
etqWar.place(x = 450, y = 200)

# Cajas de texto
etqNombre = tkinter.Label(ventana, text = "Nombre", font = "Arial 12")
etqNombre.place(x = 50, y = 50)
#etqNombre.grid(row=5, column=2)
cajaNombre = tkinter.Entry(ventana, font = "Arial 12")
cajaNombre.place(x = 200, y = 50)


etqEdad = tkinter.Label(ventana, text = "Edad", font = "Arial 12")
etqEdad.place(x = 50, y = 100)
cajaEdad = tkinter.Entry(ventana, font = "Arial 12")
cajaEdad.place(x = 200, y = 100)

etqSexo = tkinter.Label(ventana, text = "Sexo", font = "Arial 12")
etqSexo.place(x = 50, y = 150)
cajaSexo = tkinter.Entry(ventana, font = "Arial 12")
cajaSexo.place(x = 200, y = 150)

etqNotas = tkinter.Label(ventana, text = "Notas Adicionales", font = "Arial 12")
etqNotas.place(x = 50, y = 200)
cajaNotas = tkinter.Entry(ventana, font = "Arial 12")
cajaNotas.place(x = 200, y = 200)

etiCO = tkinter.Label(ventana, text = "Campos obligatorios", font= "Arial 16")
etiCO.place(x = 50, y = 250)

etqdTest = tkinter.Label(ventana, text = "Duración del Test", font = "Arial 12")
etqdTest.place(x = 50, y = 300)
cajadTest = tkinter.Entry(ventana, font = "Arial 12")
cajadTest.place(x = 200, y = 300)

etqCOM = tkinter.Label(ventana, text = "Puerto COM", font = "Arial 12")
etqCOM.place(x = 50, y = 350)
cajaCOM = tkinter.Entry(ventana, font = "Arial 12")
cajaCOM.place(x = 200, y = 350)

if __name__ == "__main__":
    ventana.mainloop()  


