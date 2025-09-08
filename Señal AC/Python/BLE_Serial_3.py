import asyncio
import serial
from bleak import BleakClient, BleakScanner
import time
from datetime import datetime
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation
import threading

#Configuración del dispositivo BLE
DEVICE_ADDRESS = "30:5D:B0:58:0D:2C"
SERVICE_UUID = "19B10000-E8F2-537E-4F6C-D104768A1214"
CHARACTERISTIC_UUID = "19B10003-E8F2-537E-4F6C-D104768A1214"

#Configuración del puerto serial
SERIAL_PORT = "COM8"
#BAUD_RATE = 115200
BAUD_RATE = 19200
#Variables de adquisición
acquisition_time = 120  # Tiempo en segundos 
start_time = None
ble_ready = threading.Event()
stop_event = threading.Event()  #Evento para detener la adquisición

#Archivos de datos
timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
file_ble = f"DC_Signal_{timestamp}.txt"
file_serial = f"AC_Signal_{timestamp}.txt"

#Datos para gráficas
data_values = []
timestamps = []
serial_data_values = []
serial_timestamps = []

# Tiempo de ventana en segundos
window_size = 10 

#Crear la figura para la gráfica
fig, (ax_ble, ax_serial) = plt.subplots(2, 1, figsize=(8, 6), sharex=True)
fig.suptitle("AC and DC excitation for EDA measurement")
ax_ble.set_ylabel("Resistance (Ω)")
#ax_ble.set_xlabel("Time (s)")
ax_ble.set_title("DC excitation")
ax_serial.set_ylabel("Resistance (Ω)")
ax_serial.set_xlabel("Time (s)")
ax_serial.set_title("AC excitation")
line_ble, = ax_ble.plot([], [], 'b-')
line_serial, = ax_serial.plot([], [], 'b-')
# ax_ble.legend()
# ax_serial.legend()

#Procesamiento de datos BLE
def process_ble_data(raw_data):
    return int.from_bytes(raw_data[:2], byteorder='little', signed=False)

def handle_ble_data(file, timestamps, data_values, raw_data):
    global start_time
    if start_time is None or stop_event.is_set():
        return  

    current_time = time.time() - start_time
    if current_time >= acquisition_time:  
        stop_event.set()  
        return 

    processed_value = process_ble_data(raw_data)

    timestamps.append(current_time)
    data_values.append(processed_value)

    with open(file, 'a') as f:
        f.write(f"{current_time:.10f}, {processed_value}\n")
        
    while timestamps and timestamps[-1] - timestamps[0] > window_size:
        timestamps.pop(0)
        data_values.pop(0)

#Procesamiento de datos Serial
def handle_serial_data(file, serial_timestamps, serial_data_values, raw_data):
    global start_time
    if start_time is None or stop_event.is_set():
        return  

    current_time = time.time() - start_time
    if current_time >= acquisition_time:
        stop_event.set()  
        return 

    try:
        processed_value = int(raw_data.strip())

        serial_timestamps.append(current_time)
        serial_data_values.append(processed_value)

        with open(file, 'a') as f:
            f.write(f"{current_time:.10f}, {processed_value}\n")
        
        while serial_timestamps and serial_timestamps[-1] - serial_timestamps[0] > window_size:
            serial_timestamps.pop(0)
            serial_data_values.pop(0)

    except ValueError:
        print(f"Error al procesar dato serial: {raw_data}")

#Conectar y recibir datos BLE
async def connect_and_receive(client):
    global start_time
    print(f"Conectado a {DEVICE_ADDRESS}")

    def notification_handler(sender, raw_data):
        handle_ble_data(file_ble, timestamps, data_values, raw_data)

    await client.start_notify(CHARACTERISTIC_UUID, notification_handler)
    print("Recibiendo datos BLE...")

    ble_ready.set()
    
    if start_time is None:
        start_time = time.time()

    while not stop_event.is_set():  
        await asyncio.sleep(1)

    print("Deteniendo recepción BLE...")
    await client.stop_notify(CHARACTERISTIC_UUID)
    await client.disconnect()

async def ble_tasks():
    print("Buscando el dispositivo BLE...")
    devices = await BleakScanner.discover()
    address = None

    for device in devices:
        if DEVICE_ADDRESS in (device.name, device.address):
            address = device.address
            print(f"Dispositivo BLE encontrado: {device.name} ({device.address})")
            break

    if not address:
        print("No se encontró el dispositivo BLE.")
        return

    client = BleakClient(address)
    await client.connect()
    print("BLE conectado.")

    await connect_and_receive(client)

#Leer datos del puerto serial
def read_serial_data():
    global start_time  

    try:
        with serial.Serial(SERIAL_PORT, BAUD_RATE, timeout=1) as ser:
            print(f"Puerto serial {SERIAL_PORT} abierto correctamente.")

            ble_ready.wait()
            print("BLE listo, iniciando recepción de datos por Serial...")
            ser.reset_input_buffer()

            if start_time is None:
                start_time = time.time()

            while not stop_event.is_set():
                raw_data = ser.readline().decode('utf-8').strip()
                if raw_data:
                    handle_serial_data(file_serial, serial_timestamps, serial_data_values, raw_data)

            print("Deteniendo recepción Serial...")

    except serial.SerialException as e:
        print(f"Error en la conexión serial: {e}")

#Actualizar la gráfica
def update_plot(frame):
    if timestamps:
        line_ble.set_data(timestamps, data_values)
    if serial_timestamps:
        line_serial.set_data(serial_timestamps, serial_data_values)
    
    for ax in [ax_ble, ax_serial]:
        ax.relim()
        ax.autoscale_view()

#Cerrar la aplicación correctamente
def on_close(event):
    print("Finalizando adquisición de datos...")
    stop_event.set()
    plt.close()

#Programa principal
def main():
    threading.Thread(target=lambda: asyncio.run(ble_tasks()), daemon=True).start()
    threading.Thread(target=read_serial_data, daemon=True).start()
    
    fig.canvas.mpl_connect('close_event', on_close)
    ani = FuncAnimation(fig, update_plot, interval=50)  
    plt.show()

if __name__ == "__main__":
    main()





