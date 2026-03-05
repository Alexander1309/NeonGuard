# NeonGuard

<p align="center">
  <img src="img/neonguard.svg" alt="NeonGuard" height="88" />
</p>

<p align="center">
  <img src="app/img/logoTEC.svg" alt="Tecnológico" height="56" />
</p>

**NeonGuard** es un sistema de monitoreo en tiempo real orientado a apoyo en la supervisión del sueño infantil. Integra una sábana sensorial con **4 sensores de presión (FSR)** y una pulsera biométrica basada en **MAX3010x** (BPM y SpO₂) para estimar un **porcentaje de anomalía** y presentarlo en un **dashboard web**.

> Nota: Este proyecto es un prototipo académico. No sustituye diagnóstico ni equipo médico.

---

## Qué hace (en 30 segundos)

- Lee presión en 4 puntos (FSR) y calcula un promedio de movimiento.
- Recibe (o comparte) signos vitales de la pulsera: **pulso** y **oxigenación**.
- Calcula un **score de anomalía 0–100%** con reglas simples (movimiento, inactividad, distribución de presión, BPM y SpO₂).
- Publica el estado por **WebSocket** para que el dashboard lo muestre en vivo.
- Permite **calibrar offsets** de los FSR desde el dashboard.

---

## Arquitectura

```mermaid
flowchart LR
  W[Pulsera ESP32-S3\nMAX3010x] -- "JSON (WebSocket :81)" --> S[Servidor ESP32 DevKit v1]
  S -- "Estado (WebSocket :81)" --> UI[Dashboard web\napp/index.html]
  UI -- "getEstado / calibrar" --> S
  W -. "(opcional/alterno) HTTP POST :82/pulsera" .-> S
```

---

## Estructura del repositorio

```
V1.0/
├── NeonGuardServer/                 # Servidor (ESP32 DevKit v1)
│   ├── NeonGuardServer.ino          # Orquestación + tareas por core
│   ├── InternetAPIServer.h          # WebSocket (puerto 81) para dashboard
│   ├── LocalPulseraReceiver.h       # HTTP receptor (puerto 82, /pulsera)
│   ├── ForceSensor.h                # Lectura FSR + score de anomalía
│   ├── LedController.h              # Estado visual (LED)
│   ├── WiFiManagerServer.h          # WiFiManager + mDNS (neonguard.local)
│   └── GlobalData.h/.cpp            # Estado global compartido
│
├── NeonGuard Pulsera/Pulsera/       # Pulsera (ESP32-S3)
│   ├── Pulsera.ino                  # Lectura MAX3010x + envío por WebSocket
│   ├── SensorPulsera.h              # BPM/SpO₂ (buffers + algoritmos)
│   ├── WiFiManagerPulsera.h         # WiFiManager + IP WS guardada en EEPROM
│   └── README_WEBSOCKET.txt         # Nota de integración
│
├── app/                             # Dashboard estático (HTML/JS/CSS)
│   ├── index.html
│   ├── main.js
│   ├── syles.css                    # (nombre real del archivo en este repo)
│   └── img/                         # Logos usados por la UI
│
└── img/                             # Logos adicionales
```

---

## Comunicación y protocolos

### Servidor (ESP32 DevKit v1)

- **WebSocket (puerto 81)**: publica el estado y recibe comandos del dashboard.
  - Comando `getEstado`: responde JSON con `puls`, `oxigenacion`, `promedio`, `anomalia`, `pulcera_con`.
  - Comando `calibrar`: ejecuta calibración de sensores FSR y devuelve `status`.
- **HTTP (puerto 82)**: receptor opcional/alterno para datos de pulsera.
  - Endpoint `POST /pulsera` con body JSON: `{ "puls": <int>, "oxigenacion": <int> }`.
  - Timeout de desconexión de pulsera: 30 s sin datos.
- **mDNS**: anuncia `neonguard.local` y el servicio `ws` en `:81`.

### Pulsera (ESP32-S3)

- Obtiene BPM y SpO₂ desde un sensor MAX3010x (ver `SensorPulsera.h`).
- Se conecta a Wi‑Fi usando **WiFiManager**.
- Configura la **IP del servidor WebSocket** desde el portal de WiFiManager y la guarda en EEPROM.
- Envía JSON por **WebSocket** a `ws://<ip_servidor>:81/`.
  - Envía cuando hay cambio en BPM/SpO₂ o cada 5 s como “latido” de comunicación.

### Dashboard web (app/)

- Conecta a WebSocket del servidor y cada 200 ms envía `getEstado`.
- Muestra BPM, SpO₂, anomalía (% y nivel), estado de pulsera y gráfica de “promedio”.
- Exporta el histórico reciente (~5 s) como **CSV** (compatible con Excel).

---

## Lógica de anomalía (score 0–100%)

La estimación está implementada en `ForceSensor::predictAnomaly()` y suma puntos hasta un máximo de 100.

| Criterio               | Condición (implementación actual)                 | Score                      |
| ---------------------- | ------------------------------------------------- | -------------------------- |
| Movimiento brusco      | `abs(sensor[i] - prev[i]) > 180`                  | +15 por sensor que dispare |
| Inactividad            | 5 ciclos consecutivos sin cambio en ningún sensor | +20                        |
| Distribución / presión | 0 sensores activos (`> 30`)                       | +25                        |
|                        | 1 sensor activo                                   | +10                        |
| BPM anormal            | `< 50` o `> 180`                                  | +25                        |
| SpO₂ baja              | `< 92`                                            | +30                        |

Niveles mostrados en el dashboard:

| Rango  | Nivel    |
| ------ | -------- |
| 0–24   | Normal   |
| 25–49  | Leve     |
| 50–74  | Moderado |
| 75–100 | Crítico  |

---

## Calibración de la sábana sensorial

La calibración guarda offsets por sensor y se ejecuta desde el dashboard.

1. Asegúrate de que la sábana/sensores estén **sin presión**.
2. Abre el dashboard y pulsa **“Calibrar Sensores”**.
3. El servidor ejecuta la calibración y responde con `✅ Calibración completada.`.

---

## Requisitos

### Hardware

- Servidor: ESP32 DevKit v1
- Pulsera: ESP32‑S3
- 4 sensores FSR conectados a pines analógicos (ver `ForceSensor.h`)
- Sensor MAX3010x para BPM/SpO₂

### Software

- Arduino IDE 2.x
- Librerías Arduino (según includes del código):
  - WiFiManager (tzapu)
  - arduinoWebSockets (`WebSocketsServer` / `WebSocketsClient`)
  - ArduinoJson
  - Preferences (ESP32 core)
  - WebServer (ESP32 core)
  - Librerías del sensor MAX3010x que proveen `MAX30105.h`, `heartRate.h`, `spo2_algorithm.h`
- Dashboard: navegador moderno; usa Chart.js vía CDN.

---

## Uso (paso a paso)

1. Flashea el servidor: abre `NeonGuardServer/NeonGuardServer.ino` y súbelo al ESP32 DevKit v1.
2. Al iniciar, el servidor abrirá un portal de configuración Wi‑Fi con:
   - SSID: `NeonGuard_Config`
   - Password: `12345678`
3. Flashea la pulsera: abre `NeonGuard Pulsera/Pulsera/Pulsera.ino` y súbelo al ESP32‑S3.
4. Configura Wi‑Fi en la pulsera (WiFiManager):
   - SSID del portal: `NeonGuard_Pulsera`
   - Password: `12345678`
   - Configura el parámetro **IP servidor WebSocket** (la IP local del ESP32 servidor).
5. Ajusta la URL del WebSocket en el dashboard:
   - Edita `app/main.js` y cambia `ws://192.168.0.50:81/` por la IP real del servidor o por `ws://neonguard.local:81/`.
6. Abre el dashboard localmente: `app/index.html`.

---

## Reiniciar configuración Wi‑Fi (Servidor)

- En el monitor serial, envía `-1`, o
- Mantén presionado el botón de reset configurado (GPIO 4) durante 5 s.

---

## Equipo

Desarrollado por el equipo de **NeonGuard**  
Instituto Tecnológico Superior de Monclova

- Programación: [Alexander Uriel Torres Pérez](https://www.facebook.com/share/1BvaWjtfng/)
- Diseño y modelado: [Luis Ángel Córdova Ceniceros](https://www.facebook.com/luis.cordova.79462815)
- Eléctrica: [Pablo Emiliano Sánchez Campos](https://www.facebook.com/pablo.sanchez.251275)
- Administración: [Aranza Dalay Vidrio Vásquez](https://www.facebook.com/share/16NrDxJBV5/), [Xitlalic Jacqueline García Saldaña](https://www.facebook.com/share/1HsM3pJrV9/)
