import asyncio
from bleak import BleakClient, BleakScanner
import time
from datetime import datetime
import matplotlib.pyplot as plt
from matplotlib.animation import FuncAnimation
import threading

# Dirección MAC del dispositivo BLE (Cámbiala según tu dispositivo)
DEVICE_ADDRESS = "30:5D:B0:58:0D:2C"

# UUIDs del servicio y característica
SERVICE_UUID = "19B10000-E8F2-537E-4F6C-D104768A1214"
CHARACTERISTIC_UUID = "19B10003-E8F2-537E-4F6C-D104768A1214"

# Almacén de datos
data_values = []
timestamps = []

# Configuración de la gráfica
fig, ax = plt.subplots(figsize=(8, 4))
ax.set_title("Sensor BLE - Datos Recibidos")
ax.set_xlabel("Tiempo (s)")
ax.set_ylabel("Valor")

# Archivo de datos
timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
file_device = f"device_{timestamp}.txt"

# Tiempo de ventana en segundos
window_size = 10  # Segundos de datos visibles en la gráfica

# Procesamiento de datos
def process_data(raw_data):
    """Convierte los datos en un número entero de 2 bytes"""
    return int.from_bytes(raw_data[:2], byteorder='little', signed=False)

def handle_data(file, timestamps, data_values, raw_data, start_time):
    """Procesa y almacena los datos recibidos"""
    current_time = time.time() - start_time
    timestamps.append(current_time)
    processed_value = process_data(raw_data)
    
    data_values.append(processed_value)

    # Guardar en archivo
    with open(file, 'a') as f:
        f.write(f"{current_time:.15f}, {processed_value}\n")

    # Eliminar datos antiguos para mantener la ventana de tiempo
    while timestamps and timestamps[-1] - timestamps[0] > window_size:
        timestamps.pop(0)
        data_values.pop(0)

# Actualizar la gráfica
def update_plot(frame):
    """Actualiza la gráfica con los datos más recientes"""
    if timestamps:
        ax.clear()
        ax.plot(timestamps, data_values)
        ax.set_title("Sensor BLE - Datos Recibidos")
        ax.set_xlabel("Tiempo (s)")
        ax.set_ylabel("Valor")

# Conectar y recibir datos de BLE
async def connect_and_receive(client):
    print(f"Conectado a {DEVICE_ADDRESS}")

    def notification_handler(sender, raw_data):
        handle_data(file_device, timestamps, data_values, raw_data, start_time)

    await client.start_notify(CHARACTERISTIC_UUID, notification_handler)
    print("Recibiendo datos del dispositivo...")

    while True:
        await asyncio.sleep(1)

async def ble_tasks():
    print("Buscando el dispositivo BLE...")
    devices = await BleakScanner.discover()
    address = None

    for device in devices:
        if DEVICE_ADDRESS in (device.name, device.address):
            address = device.address
            print(f"Dispositivo encontrado: {device.name} ({device.address})")
            break

    if not address:
        print("No se encontró el dispositivo.")
        return

    global start_time
    start_time = time.time()

    client = BleakClient(address)
    await client.connect()
    print("Dispositivo conectado.")

    await connect_and_receive(client)

# Ejecutar BLE en un hilo
def run_ble_loop():
    asyncio.run(ble_tasks())

# Cerrar la aplicación correctamente
def on_close(event):
    print("Cerrando la ventana, deteniendo BLE...")
    plt.close()

# Programa principal
def main():
    threading.Thread(target=run_ble_loop, daemon=True).start()
    fig.canvas.mpl_connect('close_event', on_close)

    ani = FuncAnimation(fig, update_plot, interval=50)
    plt.show()

if __name__ == "__main__":
    main()
