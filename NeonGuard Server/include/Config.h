#ifndef CONFIG_H
#define CONFIG_H

// 📶 Wi-Fi Manager
#define SSID_APT "NeonGuard_Config"
#define PASS_APT "12345678"
#define PIN_BOTON_RESET 4
#define RESET_HOLD_TIME 1000
#define MDNS_HOST "neonguard"

// 🟢 LED de estado
#define STATUS_LED_PIN 2

// 🌐 Puerto del Servidor HTTP
#define HTTP_SERVER_PORT 82

// ⌛ Timeout para considerar la pulsera desconectada (en ms)
#define VITALS_TIMEOUT_MS 30000

// 🌐 Puerto del Servidor WebSocket
#define WEBSOCKET_PORT 81

// 🧠 Sensores
#define FSR_1_PIN 32
#define FSR_2_PIN 33
#define FSR_3_PIN 34
#define FSR_4_PIN 35
#define FSR_SENSOR_COUNT 4
#define FSR_MAX_ANALOG 1024.0

// 🔧 Calibración
#define FSR_PREF_NAMESPACE "ForceData"
#define FSR_OFFSET_KEY_PREFIX "offset"
#define FSR_BASELINE_KEY_PREFIX "base"
#define FSR_DEFAULT_OFFSET 200

// ✅ Features para el modelo IA
#define FSR_FEATURE_COUNT 6

#endif
