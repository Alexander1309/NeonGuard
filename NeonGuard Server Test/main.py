import websocket
import json
import threading
import socket
import asyncio
import websockets
import random
import time

# Configuración del WebSocket
WS_IP = "10.103.224.159"
WS_PORT = 81
WS_URL = f"ws://{WS_IP}:{WS_PORT}"

# Variables globales para simulación
simulation_active = False
current_ws = None
envio_contador = 0
secuencia_fase = 0  # 0: sin riesgo, 1: riesgo medio, 2: riesgo grave

# Variables para reconexión
reconnect_active = False
max_reconnect_attempts = 5
reconnect_delay = 5  # segundos inicial
connection_lost = False

# Función para generar datos realistas de neonato con secuencia controlada
def generar_datos_neonato():
    global envio_contador, secuencia_fase
    
    # Determinar el tipo de riesgo según la secuencia
    # Patrón: 5 sin riesgo → 1 medio → 1 grave → repetir
    envio_contador += 1
    
    if secuencia_fase == 0:  # Fase sin riesgo (5 envíos)
        tipo_riesgo = "sin_riesgo"
        if envio_contador >= 5:
            secuencia_fase = 1
            envio_contador = 0
    elif secuencia_fase == 1:  # Fase riesgo medio (1 envío)
        tipo_riesgo = "medio"
        if envio_contador >= 1:
            secuencia_fase = 2
            envio_contador = 0
    else:  # secuencia_fase == 2: Fase riesgo grave (1 envío)
        tipo_riesgo = "grave"
        if envio_contador >= 1:
            secuencia_fase = 0
            envio_contador = 0
    
    # Generar datos según el tipo de riesgo requerido
    if tipo_riesgo == "sin_riesgo":
        # Generar valores normales para anomalía 0-45
        puls = random.randint(110, 170)  # FC normal
        oxigenacion = random.randint(96, 100)  # SatO2 normal
        anomalia = random.randint(0, 45)  # Sin riesgo
        
    elif tipo_riesgo == "medio":
        # Generar valores para anomalía 45-70
        if random.random() < 0.6:  # 60% por FC alterada
            puls = random.choice([random.randint(95, 109), random.randint(171, 185)])
            oxigenacion = random.randint(93, 98)
        else:  # 40% por SatO2 baja
            puls = random.randint(110, 170)
            oxigenacion = random.randint(88, 95)
        anomalia = random.randint(45, 70)  # Riesgo medio
        
    else:  # tipo_riesgo == "grave"
        # Generar valores para anomalía >70
        if random.random() < 0.7:  # 70% combinación crítica
            puls = random.choice([random.randint(80, 95), random.randint(185, 200)])
            oxigenacion = random.randint(80, 90)
        else:  # 30% un factor muy alterado
            if random.random() < 0.5:
                puls = random.randint(75, 90)  # FC muy baja
                oxigenacion = random.randint(93, 98)
            else:
                puls = random.randint(110, 170)
                oxigenacion = random.randint(75, 87)  # SatO2 muy baja
        anomalia = random.randint(70, 100)  # Riesgo grave
    
    return puls, oxigenacion, anomalia

# Función de reconexión automática
def reconnect_websocket():
    global current_ws, reconnect_active, connection_lost
    
    reconnect_active = True
    attempt = 0
    delay = reconnect_delay
    
    while reconnect_active and attempt < max_reconnect_attempts and connection_lost:
        attempt += 1
        print(f"🔄 Intento de reconexión {attempt}/{max_reconnect_attempts} en {delay} segundos...")
        time.sleep(delay)
        
        try:
            # Crear nueva conexión
            print(f"🔗 Conectando a {WS_URL}...")
            new_ws = websocket.WebSocketApp(
                WS_URL,
                on_open=on_reconnect_open,
                on_message=on_message,
                on_error=on_error,
                on_close=on_close
            )
            
            # Intentar conexión en un hilo separado
            def run_connection():
                new_ws.run_forever()
            
            connection_thread = threading.Thread(target=run_connection, daemon=True)
            connection_thread.start()
            
            # Esperar un poco para ver si la conexión es exitosa
            time.sleep(3)
            
            if current_ws and hasattr(current_ws, 'sock') and current_ws.sock:
                print("✅ Reconexión exitosa!")
                connection_lost = False
                reconnect_active = False
                return
                
        except Exception as e:
            print(f"❌ Error en reconexión: {e}")
        
        # Backoff exponencial con límite
        delay = min(delay * 2, 60)
    
    if attempt >= max_reconnect_attempts:
        print("❌ Se agotaron los intentos de reconexión")
        simulation_active = False
    
    reconnect_active = False

# Función mejorada de simulación automática con manejo de errores
def simulacion_automatica():
    global simulation_active, current_ws, envio_contador, secuencia_fase, connection_lost
    
    # Resetear contadores al iniciar
    envio_contador = 0
    secuencia_fase = 0
    
    while simulation_active:
        try:
            if not current_ws or connection_lost:
                print("⏸️ Esperando reconexión...")
                time.sleep(5)
                continue
                
            puls, oxigenacion, anomalia = generar_datos_neonato()
            
            # Mantener otros valores base
            datos = {
                "weight": round(random.uniform(2.5, 4.0), 2),  # Peso neonato en kg
                "movement": round(random.uniform(0.0, 2.0), 2),  # Movimiento bajo
                "puls": puls,
                "oxigenacion": oxigenacion,
                "promedio": round((puls + oxigenacion) / 2, 1),
                "anomalia": anomalia,
                "pulseraConectada": True
            }
            
            # Enviar datos con manejo de errores
            try:
                current_ws.send(json.dumps(datos))
                
                # Mostrar estado de riesgo
                if anomalia <= 45:
                    riesgo = "SIN RIESGO"
                    emoji = "✅"
                elif anomalia <= 70:
                    riesgo = "RIESGO MEDIO"
                    emoji = "⚠️"
                else:
                    riesgo = "RIESGO GRAVE"
                    emoji = "🚨"
                
                # Mostrar información de secuencia
                fase_nombre = ["Sin Riesgo", "Medio", "Grave"][secuencia_fase]
                print(f"🤖 Simulación [{fase_nombre} {envio_contador}]: FC={puls}lpm, SatO2={oxigenacion}%, Anomalía={anomalia} {emoji}{riesgo}")
                
            except websocket.WebSocketConnectionClosedException:
                print("⚠️ Conexión WebSocket cerrada durante envío")
                connection_lost = True
                if not reconnect_active:
                    reconnect_thread = threading.Thread(target=reconnect_websocket, daemon=True)
                    reconnect_thread.start()
                continue
                
            except Exception as e:
                print(f"❌ Error enviando datos: {e}")
                connection_lost = True
                if not reconnect_active:
                    reconnect_thread = threading.Thread(target=reconnect_websocket, daemon=True)
                    reconnect_thread.start()
                continue
                
        except Exception as e:
            print(f"❌ Error en simulación: {e}")
            
        time.sleep(10)  # Esperar 10 segundos
    
    print("🛑 Simulación automática detenida")

# Callbacks del WebSocket
def on_message(ws, message):
    global simulation_active, current_ws, envio_contador, secuencia_fase
    try:
        data = json.loads(message)
        print("📡 Datos recibidos:", data)
    except Exception:
        print("Mensaje recibido:", message)
    finally:
        # Preguntar de nuevo al usuario solo si no hay simulación activa
        if not simulation_active:
            process_user_command(ws)

def on_error(ws, error):
    global connection_lost, reconnect_active
    print(f"❌ Error WebSocket: {error}")
    connection_lost = True
    if not reconnect_active and simulation_active:
        reconnect_thread = threading.Thread(target=reconnect_websocket, daemon=True)
        reconnect_thread.start()

def on_close(ws, close_status_code, close_msg):
    global connection_lost, reconnect_active, current_ws
    print(f"🔴 Conexión cerrada - Código: {close_status_code}, Mensaje: {close_msg}")
    connection_lost = True
    current_ws = None
    if not reconnect_active and simulation_active:
        reconnect_thread = threading.Thread(target=reconnect_websocket, daemon=True)
        reconnect_thread.start()

def on_reconnect_open(ws):
    global current_ws, connection_lost
    print("🟢 Reconectado al WebSocket del ESP32")
    current_ws = ws
    connection_lost = False

def process_user_command(ws):
    global simulation_active, current_ws, envio_contador, secuencia_fase
    cmd = input("Escribe comando (get/cali/send/xend/sim/stop): ").strip().lower()
    if cmd == "get":
        ws.send("get_data")
    elif cmd == "cali":
        ws.send("calibrate")
    elif cmd == "send":
        datos = {
            "weight": 70,
            "movement": 1,
            "puls": 80,
            "oxigenacion": 98,
            "promedio": 85,
            "anomalia": 0,
            "pulseraConectada": True
        }
        ws.send(json.dumps(datos))
        print("Mensaje JSON enviado al WebSocket.")
    elif cmd == "xend":
        # Pedir valores al usuario
        try:
            weight = float(input("weight: "))
            movement = float(input("movement: "))
            puls = int(input("puls: "))
            oxigenacion = int(input("oxigenacion: "))
            promedio = float(input("promedio: "))
            anomalia = int(input("anomalia: "))
            pulseraConectada = bool(input("pulseraConectada (0/1): "))
            datos = {
                "weight": weight,
                "movement": movement,
                "puls": puls,
                "oxigenacion": oxigenacion,
                "promedio": promedio,
                "anomalia": anomalia,
                "pulseraConectada": pulseraConectada
            }
            ws.send(json.dumps(datos))
            print("Mensaje JSON personalizado enviado al WebSocket.")
        except Exception as e:
            print(f"Error en los datos: {e}")
    elif cmd == "sim":
        if not simulation_active:
            simulation_active = True
            current_ws = ws
            # Iniciar simulación en hilo separado
            sim_thread = threading.Thread(target=simulacion_automatica, daemon=True)
            sim_thread.start()
            print("🤖 Simulación automática iniciada (cada 10 segundos)")
        else:
            print("⚠️ La simulación ya está activa")
    elif cmd == "stop":
        simulation_active = False
        current_ws = None
        envio_contador = 0
        secuencia_fase = 0
        print("🛑 Simulación detenida")

def on_open(ws):
    global current_ws, connection_lost
    print("🟢 Conectado al WebSocket del ESP32")
    current_ws = ws
    connection_lost = False
    # Primer input
    process_user_command(ws)

# Crear cliente WebSocket con reintentos automáticos
def create_websocket_connection():
    global current_ws, connection_lost
    
    print(f"🔗 Conectando a {WS_URL}...")
    ws = websocket.WebSocketApp(
        WS_URL,
        on_open=on_open,
        on_message=on_message,
        on_error=on_error,
        on_close=on_close
    )
    return ws

def main():
    global current_ws, connection_lost
    
    print("🚀 Iniciando cliente WebSocket NeonGuard...")
    print(f"📡 Servidor: {WS_URL}")
    print("📋 Comandos disponibles:")
    print("   get  - Solicitar datos del sensor")
    print("   cali - Calibrar sensor")
    print("   send - Enviar datos de prueba")
    print("   xend - Enviar datos personalizados")
    print("   sim  - Iniciar simulación automática")
    print("   stop - Detener simulación")
    print("-" * 50)
    
    # Crear y ejecutar conexión inicial
    ws = create_websocket_connection()
    
    try:
        # Ejecutar cliente (bloqueante)
        ws.run_forever()
    except KeyboardInterrupt:
        print("\n🛑 Detenido por el usuario")
        global simulation_active
        simulation_active = False
    except Exception as e:
        print(f"❌ Error fatal: {e}")

if __name__ == "__main__":
    main()
