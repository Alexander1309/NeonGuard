# NeonGuard (V2.0)

<p align="center">
  <img src="img/neonguard.svg" alt="NeonGuard" height="88" />
</p>

<p align="center">
  <img src="img/LogoTecNm.svg" alt="TecNM" height="56" />
</p>

Sistema prototipo para monitoreo y visualización de señales relacionadas con el sueño infantil, integrando:

- **Sábana sensorial** con 4 sensores FSR (presión/movimiento estimado).
- **Servidor ESP32** (DevKit v1 / `esp32dev`) como concentrador de datos y publicación en tiempo real.
- **App móvil (Flutter)** como dashboard en vivo + notificaciones.
- Scripts auxiliares: **IA (Python)** para entrenar/exportar modelo y un **cliente de prueba** para simular datos.

> Aviso: proyecto académico/prototipo. No sustituye diagnóstico, tratamiento ni equipo médico.

---

## Contenido

- [Visión general](#visión-general)
- [Arquitectura](#arquitectura)
- [Estructura del repositorio (V2.0)](#estructura-del-repositorio-v20)
- [Protocolos y formato de datos](#protocolos-y-formato-de-datos)
- [Puesta en marcha](#puesta-en-marcha)
- [Operación y calibración](#operación-y-calibración)
- [IA (entrenamiento y export)](#ia-entrenamiento-y-export)
- [Troubleshooting](#troubleshooting)

---

## Visión general

El flujo principal de V2.0 es:

1. El **ESP32 servidor** lee sensores FSR y calcula métricas locales (**peso estimado** y **nivel de movimiento**).
2. El servidor publica métricas por **WebSocket** para que consumidores (App Flutter / scripts) las muestren en vivo.
3. El servidor también puede **recibir actualizaciones** por WebSocket en formato JSON (por ejemplo: pulso, SpO₂, anomalía), y las re-broadcast a todos los clientes.

En el código actual:

- La comunicación activa está implementada por **WebSocket en puerto 81**.
- Existe un **puerto HTTP definido (82)** en configuración, pero no hay endpoints HTTP propios implementados en esta V2.0 (queda como constante reservada/pendiente).

---

## Arquitectura

```mermaid
flowchart LR
  ESP["ESP32 DevKit v1 (Servidor)<br/>FSR (peso/mov)<br/>WiFiManager portal<br/>WebSocket :81"] -- "JSON estado / broadcast" --> APP["App Flutter (neon_guard_app)<br/>Dashboard + notificaciones"]
  TEST["Cliente de prueba (Python)<br/>Simula JSON"] -- "JSON → WS :81" --> ESP
  IA["IA (Python)<br/>Export model_data.h"] -. "artefacto" .-> ESP
  WEB["Web oficial (HTML/CSS/JS)<br/>Landing + tienda"] -. "no integra HW" .-> APP
```

---

## Estructura del repositorio (V2.0)

```
V2.0/
├── neon_guard_app/                 # App Flutter (dashboard móvil)
├── NeonGuard Server/               # Firmware servidor ESP32 (PlatformIO)
├── NeonGuard Bracelet/             # Firmware pulsera (PlatformIO) (actualmente stub)
├── NeonGuard Server Test/          # Cliente de prueba / simulador WS (Python)
├── NeonGuard IA/                   # Entrenamiento/export de modelo (Python)
├── NeonGuard Pagina Web/           # Sitio web oficial (SPA estática)
└── img/                            # Logos
```

### Componentes

**1) Servidor ESP32** (`NeonGuard Server/`)

- Conexión Wi‑Fi con portal de configuración (**WiFiManager**).
- Lectura de 4 FSR en pines analógicos definidos en `include/Config.h`.
- Calibración de baseline guardada en memoria (Preferences).
- Publicación y recepción de datos por WebSocket.

**2) App Flutter** (`neon_guard_app/`)

- Consume el WebSocket del servidor (`ws://<ip>:81`).
- Dashboard en vivo (gráficas / métricas) + exportación (PDF/compartir) según UI.
- Notificaciones locales (con limitaciones explícitas en el código: timers, no garantiza ejecución si la app fue terminada).

**3) IA (Python)** (`NeonGuard IA/`)

- Entrena un MLP con scikit-learn y exporta pesos a `model_data.h` (formato C) para integración tipo TinyML.

**4) Cliente de prueba (Python)** (`NeonGuard Server Test/`)

- Permite simular señales realistas (FC/SpO₂/anomalía) y enviarlas al servidor por WS.

**5) Sitio web oficial** (`NeonGuard Pagina Web/`)

- Landing/tienda/FAQ en SPA estática. No consume el WebSocket del hardware.

---

## Protocolos y formato de datos

### WebSocket (Servidor ESP32)

- **URL**: `ws://<ip_del_esp32>:81`
- **Servidor**: `NeonGuard Server/lib/WebSocketServer/`

#### Comandos (texto plano)

- `get_data` → el servidor responde con un JSON de estado al cliente que lo solicitó.
- `calibrate` → calibra baseline FSR (con la sábana sin presión) y responde un JSON con `status`.

#### Mensajes JSON (entrada/salida)

El servidor publica y/o re-emite un JSON con este shape (campos opcionales según fuente):

```json
{
  "weight": 0.0,
  "movement": 0.0,
  "puls": 0,
  "oxigenacion": 0,
  "promedio": 0,
  "anomalia": 0,
  "pulseraConectada": false
}
```

Notas:

- `weight` y `movement` los calcula el servidor a partir de FSR.
- `puls`, `oxigenacion`, `promedio`, `anomalia` pueden venir de otra fuente (por ejemplo un cliente externo que los envía por WS) y el servidor los guarda globalmente para broadcast.
- `anomalia` en la app se trata como **score 0–100** (numérico).

#### Ejemplo: enviar datos al servidor (cliente externo)

```json
{
  "weight": 3.2,
  "movement": 0.12,
  "puls": 145,
  "oxigenacion": 98,
  "promedio": 121.5,
  "anomalia": 15,
  "pulseraConectada": true
}
```

#### Prefijo `pulsera_data:`

El servidor acepta mensajes que empiecen con `pulsera_data:` y buscará el JSON dentro del payload (desde el primer `{`). Esto permite encapsular datos de pulsera sin cambiar el canal.

---

## Puesta en marcha

### Requisitos

**Firmware (ESP32 / PlatformIO)**

- VS Code + extensión PlatformIO
- Drivers/puerto serie configurado

**App (Flutter)**

- Flutter SDK (Dart >= 3.8)
- Android Studio (SDK/ADB) o dispositivo Android

**Python (IA y test)**

- Python 3.10+ recomendado

---

### 1) Servidor ESP32 (PlatformIO)

Proyecto: `NeonGuard Server/`

1. Abrir la carpeta `NeonGuard Server/` en VS Code.
2. Conectar el ESP32 DevKit v1.
3. Compilar y flashear con PlatformIO (`env:esp32dev`).
4. Abrir monitor serial a 115200.

#### Configuración Wi‑Fi (WiFiManager)

- Si no hay red guardada (o falla conexión), el ESP32 levanta un AP de configuración:
  - SSID: `NeonGuard_Config`
  - Password: `12345678`
- El portal también expone campos para IP estática: `Static IP`, `Gateway`, `Subnet`, `DNS`.

---

### 2) App Flutter (dashboard móvil)

Proyecto: `neon_guard_app/`

1. Instalar dependencias: `flutter pub get`.
2. Ejecutar en dispositivo/emulador: `flutter run`.
3. En la pantalla de perfil/configuración, ajustar la URL del servidor:
   - Ejemplo: `ws://192.168.0.50:81`

Credenciales simuladas (según el código actual):

- Email: `neonguard@gmail.com`
- Password: `1234`

---

### 3) Simulación de datos (cliente Python)

Proyecto: `NeonGuard Server Test/`

Este script se conecta al WebSocket y puede:

- Pedir estado: `get_data`
- Calibrar: `calibrate`
- Enviar JSON periódicamente simulando fases de riesgo

Edita IP/puerto en el script y ejecuta:

```bash
python main.py
```

---

## Operación y calibración

### Calibración FSR

La calibración guarda el baseline de cada FSR en memoria persistente.

Recomendación operativa:

1. Sábana/sensores **sin presión**.
2. Enviar `calibrate` por WebSocket (desde la app o cliente test).
3. Confirmación esperada: `{"status":"✅ Calibración completada"}`.

---

## IA (entrenamiento y export)

Carpeta: `NeonGuard IA/`

- `main.py` entrena un `MLPClassifier` con `datos.csv` y exporta pesos a `model_data.h`.
- `test.py` reconstruye el modelo desde `model_data.h` y evalúa casos de prueba.

Salida principal:

- `model_data.h` (incluye `#define INPUT_SIZE ...` y el arreglo `model_data[]`).

Nota: la integración del modelo dentro del firmware (TinyML) depende del código del servidor y puede requerir adaptar el formato/arena/tamaño del modelo.

---

## Troubleshooting

### No conecta la app al WebSocket

- Verifica que el teléfono y el ESP32 estén en la **misma red**.
- Confirma la URL `ws://<ip>:81` (sin trailing slash es válido).
- Revisa el monitor serial del ESP32 para confirmar que el servidor inició (`WebSocket iniciado en puerto 81`).

### Reset de Wi‑Fi

En el servidor, se soporta reset por:

- Enviar `-1` por el monitor serial, o
- Mantener presionado el botón configurado (GPIO definido en `Config.h`) hasta disparar el borrado.

### Datos “en cero”

- Si `weight/movement` no cambian o parecen erráticos, recalibra baseline con la sábana sin carga.
- Si `puls/oxigenacion/anomalia` se quedan en 0, recuerda que el servidor solo los actualiza cuando un cliente los envía (o si se implementa pulsera real).
