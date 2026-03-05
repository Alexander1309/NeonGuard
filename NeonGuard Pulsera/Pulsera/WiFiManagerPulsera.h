// WiFiManagerPulsera.h
#ifndef WIFIMANAGERPULSERA_H
#define WIFIMANAGERPULSERA_H

#include <WiFi.h>
#include <WiFiManager.h> // https://github.com/tzapu/WiFiManager

#include <EEPROM.h>
#define EEPROM_SIZE 64
#define ADDR_WEBSOCKET_IP 0

String websocketIP = "192.168.1.100"; // Valor por defecto

void guardarWebSocketIP(const String &ip)
{
  EEPROM.begin(EEPROM_SIZE);
  for (int i = 0; i < 32; i++)
  {
    if (i < ip.length())
      EEPROM.write(ADDR_WEBSOCKET_IP + i, ip[i]);
    else
      EEPROM.write(ADDR_WEBSOCKET_IP + i, 0);
  }
  EEPROM.commit();
}

String cargarWebSocketIP()
{
  EEPROM.begin(EEPROM_SIZE);
  char ip[33];
  for (int i = 0; i < 32; i++)
  {
    ip[i] = EEPROM.read(ADDR_WEBSOCKET_IP + i);
  }
  ip[32] = '\0';
  String result = String(ip);
  if (result.length() > 6)
    return result;
  return websocketIP;
}

void iniciarWiFi()
{
  WiFiManager wm;
  wm.setDebugOutput(true);

  // Parámetro para la IP del WebSocket
  WiFiManagerParameter custom_ws_ip("wsip", "IP servidor WebSocket", cargarWebSocketIP().c_str(), 32);
  wm.addParameter(&custom_ws_ip);

  bool res = wm.autoConnect("NeonGuard_Pulsera", "12345678");

  if (!res)
  {
    Serial.println("❌ Falló la conexión o configuración. Reiniciando...");
    ESP.restart();
  }
  else
  {
    Serial.print("✅ Conectado a: ");
    Serial.println(WiFi.SSID());
    Serial.print("📡 IP asignada: ");
    Serial.println(WiFi.localIP());
    // Guardar la IP del WebSocket
    websocketIP = String(custom_ws_ip.getValue());
    guardarWebSocketIP(websocketIP);
    Serial.print("🔗 IP WebSocket configurada: ");
    Serial.println(websocketIP);
  }
}

#endif
