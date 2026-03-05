#include "WiFiManagerPulsera.h"
#include "SensorPulsera.h"

#include <HTTPClient.h>
#include <ArduinoJson.h>
#include <WebSocketsClient.h>

#define LED_PIN 2

SensorPulsera sensorPulsera;
WebSocketsClient webSocket;
extern String websocketIP;

int ultimoBPM = -1;
int ultimoSpO2 = -1;
unsigned long ultimoEnvio = 0;
const unsigned long INTERVALO_LATIDO = 5000;

void webSocketEvent(WStype_t type, uint8_t *payload, size_t length)
{
  switch (type)
  {
  case WStype_DISCONNECTED:
    Serial.println("[WebSocket] ❌ Desconectado!");
    break;
  case WStype_CONNECTED:
    Serial.println("[WebSocket] ✅ Conectado al servidor!");
    break;
  case WStype_TEXT:
    Serial.printf("[WebSocket] 📩 Mensaje recibido: %s\n", payload);
    break;
  default:
    break;
  }
}

void setup()
{
  Serial.begin(115200);
  pinMode(LED_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);

  Serial.println("🔌 Iniciando WiFi...");
  iniciarWiFi();

  if (WiFi.status() == WL_CONNECTED)
  {
    Serial.println("✅ Conectado al WiFi");
    Serial.println("🌐 IP local: " + WiFi.localIP().toString());
  }
  else
  {
    Serial.println("❌ Error al conectar al WiFi");
  }

  // Inicializar WebSocket
  Serial.print("🔗 Conectando a WebSocket en IP: ");
  Serial.println(websocketIP);
  webSocket.begin(websocketIP.c_str(), 81, "/");
  webSocket.onEvent(webSocketEvent);
  webSocket.setReconnectInterval(5000);

  Serial.println("🔎 Iniciando sensor MAX30105...");
  sensorPulsera.iniciar();
  Serial.println("✅ Sensor listo");
}

void enviarDatos(int bpm, int spo2, bool forzado = false)
{
  StaticJsonDocument<128> doc;
  doc["puls"] = bpm;
  doc["oxigenacion"] = spo2;

  String jsonStr;
  serializeJson(doc, jsonStr);

  // Enviar por WebSocket
  if (webSocket.isConnected())
  {
    webSocket.sendTXT(jsonStr);
    Serial.printf("📤 WebSocket enviado => BPM: %d | SpO2: %d\n", bpm, spo2);
    Serial.printf("🌐 URL WebSocket: ws://%s:81/\n", websocketIP.c_str());
    Serial.println("📡 Estado: Conectado");
    ultimoEnvio = millis();
  }
  else
  {
    Serial.println("❌ WebSocket no conectado, intentando reconectar...");
    Serial.printf("🌐 URL WebSocket: ws://%s:81/\n", websocketIP.c_str());
    Serial.println("📡 Estado: Desconectado");
    webSocket.begin(websocketIP.c_str(), 81, "/");
  }
}

void loop()
{
  webSocket.loop();
  if (WiFi.status() == WL_CONNECTED)
  {
    int bpm = sensorPulsera.obtenerBPM();
    int spo2 = sensorPulsera.obtenerSpO2();

    // Siempre imprimir valores actuales del sensor
    Serial.printf("❤️ BPM: %d | 🩸 SpO2: %d\n", bpm, spo2);

    if (bpm > 0 && spo2 > 0 && (bpm != ultimoBPM || spo2 != ultimoSpO2))
    {
      ultimoBPM = bpm;
      ultimoSpO2 = spo2;
      digitalWrite(LED_PIN, HIGH);
      enviarDatos(bpm, spo2);
    }

    digitalWrite(LED_PIN, LOW);

    if (millis() - ultimoEnvio > INTERVALO_LATIDO)
    {
      enviarDatos(ultimoBPM, ultimoSpO2, true);
    }
  }
  else
  {
    Serial.println("🚫 WiFi desconectado. Reintentando...");
    iniciarWiFi();
  }
}
