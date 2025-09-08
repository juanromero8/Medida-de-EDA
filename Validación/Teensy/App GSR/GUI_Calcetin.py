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

import serial
import struct
import os

#%% Functions paciente
def LoopCalcetin():
    loaded_list = leer_json(filename)
    loaded_list_presion = leer_json_presion(filename2)
    global running 
    global tiempo_inicial
    global t
    global t2
    global t3
    global vector_pwm
    global vector_dc
    global vector_presion
    global vector_temperatura 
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
            reading_presion = ser.readline().decode()
            reading_temperatura = ser.readline().decode()
            if reading_pwm != '' and reading_dc != '':
                t.append(tiempo - tiempo_inicial)
                x = int(reading_pwm)
                readings_pwm.append(x)
                y = int(reading_dc)
                readings_dc.append(y)
                plot_rt(t[count], int(reading_pwm), int(reading_dc))
                write_json(t[count], int(reading_pwm), int(reading_dc))
                count = count + 1
            
            if reading_presion != '':
                t2.append(tiempo - tiempo_inicial)
                p = float(reading_presion)
                readings_presion.append(p)
                plot_presion(t2[count -1], float(reading_presion))
                write_json_presion(t2[count -1], float(reading_presion))

            if reading_temperatura != '':
                t3.append(tiempo - tiempo_inicial)
                b = float(reading_temperatura)
                readings_temperatura.append(b)
                plot_temperatura(t3[count -1], float(reading_temperatura))
                write_json_temperatura(t3[count -1], float(reading_temperatura))

            #count = count +1
            ser.flushInput()
            time.sleep(0.050)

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
        t2, vector_presion = mostrar_datos_presion(t2, readings_presion)
        t3, vector_temperatura = mostrar_datos_temperatura(t3, readings_temperatura)

        t = np.asarray(t)
        t2 = np.asarray(t2)
        t3 = np.asarray(t3)


        if (s != 2):
            guardar_json(filename)
            guardar_json_presion(filename2)
            guardar_json_temperatura(filename3)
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

    #mostrar_lista(cond)
    #mostrar_lista_presion(vector_presion)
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
        conv_mat.append(lst[3])
        conv_mat.append(lst[4])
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
        conv_mat.append(lst[3])
        conv_mat.append(lst[4])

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

    with open(filename, 'w') as outfile:
        json.dump(data_list, outfile,indent=2)

def guardar_json_presion(filename2):
    t2.reshape([len(t2), 1])
    vector_presion.reshape([len(vector_presion) ,1])

    data_mat_presion = list()
    data_mat_presion.append(t2.tolist())
    data_mat_presion.append(vector_presion.tolist())

    if os.path.isfile(filename2):
        with open(filename2, 'r') as infile:
            data_list_presion = json.load(infile)
    else:
        data_list_presion = list()
    data_list_presion.append(data_mat_presion)

    with open(filename2, 'w') as outfile:
        json.dump(data_mat_presion, outfile)

def guardar_json_temperatura(filename3):
    t3.reshape([len(t3), 1])
    vector_temperatura.reshape([len(vector_temperatura) ,1])

    data_mat_temperatura = list()
    data_mat_temperatura.append(t3.tolist())
    data_mat_temperatura.append(vector_temperatura.tolist())

    if os.path.isfile(filename3):
        with open(filename3, 'r') as infile:
            data_list_temperatura = json.load(infile)
    else:
        data_list_temperatura = list()
    data_list_temperatura.append(data_mat_temperatura)

    with open(filename3, 'w') as outfile:
        json.dump(data_mat_temperatura, outfile)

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

def mostrar_datos_presion(t2, readings_presion):
    vector_presion = np.asarray(readings_presion)
    t2 = np.asarray(t2)
    
    tiempo_final = time.time()

    count = len(t2)
    tiempo_final = t[len(t2) -1]
    #tiempo_final = t[len(t2)]
    tiempo_inicial = t2[0]

    plt.figure(2)
    plt.plot(t2, vector_presion)
    plt.title("Lectura Presión")
    plt.show()

    return t2, vector_presion

def mostrar_datos_temperatura(t3, readings_temperatura):
    vector_temperatura = np.asarray(readings_temperatura)
    t3 = np.asarray(t3)
    
    tiempo_final = time.time()

    count = len(t3)
    tiempo_final = t3[len(t) -1]
    tiempo_inicial = t3[0]

    plt.figure(3)
    plt.plot(t3, vector_temperatura)
    plt.title("Lectura Temperatura")
    plt.show()

    return t3, vector_temperatura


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
    plt.pause(0.010)

def plot_presion(x, y):
    plt.ion()
    plt.figure(2)
    plt.plot(x,y, 'b.')
    plt.title("Lectura Presión")
    plt.show()
    plt.pause(0.001)

def plot_temperatura(x, y):
    plt.ion()
    plt.figure(3)
    plt.plot(x,y, 'b.')
    plt.title("Lectura Temperatura")
    plt.show()
    plt.pause(0.001)

def write_json(x, y, z):
    data_gsr = np.array([x, y, z]).tolist()
    with open('data_gsr.json', 'w') as outfile:
        json.dump(data_gsr, outfile,indent=2)

def write_json_presion(x, y):
    data_presion = np.array([x, y]).tolist()
    with open('data_presion.json','a') as outfile:
        json.dump(data_presion, outfile)

def write_json_temperatura(x, y):
    data_temperatura = np.array([x, y]).tolist()
    with open('data_temperatura.json','a') as outfile:
        json.dump(data_temperatura, outfile)

def leer_json(filename):
    try:
        with open(filename, "r") as infile:
            loaded_list = json.load(infile)
    except FileNotFoundError:
        loaded_list = []


    # with open(filename, "r") as infile:
    #     loaded_list = json.load(infile)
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

def leer_json_presion(filename2):
    try:
        with open(filename2, "r") as infile:
            loaded_list_presion = json.load(infile)
    except FileNotFoundError:
        loaded_list_presion = []


    # with open(filename, "r") as infile:
    #     loaded_list = json.load(infile)
    con = 0
    for lst in loaded_list_presion:
        t_presion = np.asarray(lst[0])
        presion = np.asarray(lst[1])
        #v2_load = np.asarray(lst[2])
        #sca = np.asarray(lst[2])
        option = lst[2]

        # mostrar_datos(t_load, v1_load, v2_load, sca, option, con)
        con = con + 1
    return loaded_list_presion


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
filename = 'GSR.json'
filename2 = 'Saves/Presion.json'
filename3 = 'Temperatura.json'
#loaded_list = leer_json(filename)

# GUI
ventana = tkinter.Tk()
ventana.geometry("700x400")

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
readings_presion = []
readings_temperatura = []
t = []
t2 = []
t3 = []
vector_pwm = []
vector_dc = []
vector_presion = []
vector_temperatura = []
scares = []
opt = 1

# Título
etiqueta = tkinter.Label(ventana, text = "Humedad, Presión y Temperatura en el pie", font= "Arial 20")
etiqueta.pack(side = tkinter.TOP)
#etiqueta.grid(row=2, column=5)

# Botones
botonPlay = tkinter.Button(ventana, text = "Play", font = "Arial 13", command = lambda: bPlay(filePaciente))
botonPlay.place(x = 500, y = 50)
#botonPlay.grid(row=5, column=6)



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

#etqCogn = tkinter.Label(ventana, text = "Nivel Cognitivo", font = "Arial 12")
#etqCogn.place(x = 50, y = 200)
#cajaCogn = tkinter.Entry(ventana, font = "Arial 12")
#cajaCogn.place(x = 200, y = 200)

#etqPrueba = tkinter.Label(ventana, text = "Prueba", font = "Arial 12")
#etqPrueba.place(x = 50, y = 250)
#cajaPrueba = tkinter.Entry(ventana, font = "Arial 12")
#cajaPrueba.place(x = 200, y = 250)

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


# etiWar = tkinter.Label(ventana, text = anuncio, font= "Arial 14")
# etiWar.place(x = 500, y = 200)

#t1 = multiprocessing.Process(target=LoopGSR,args=(running,))

if __name__ == "__main__":
    ventana.mainloop()    