#include <Arduino.h>
#include "Global.h"

#include "ChameleonLedController.h"
#include "NetworkManager.h"
#include "FsrSensor.h"
#include "WebSocketServer.h"

ChameleonLedController leds;
NetworkManager network(leds);
FsrSensor fsr;
WebSocketServer server(fsr, 81);

void setup()
{
  Serial.begin(115200);

  network.begin();
  network.showStoredCredentials();

  fsr.loadBaseline();
  Serial.println("FSR baseline loaded. Place baby to start measurements.");
  server.begin();
}

void loop()
{
  leds.update();
  network.handleWiFiResetTriggers();

  uint8_t status = network.checkNetworkStatus();
  switch (status)
  {
  case 0:
    leds.blink();
    break; // AP o no conectado
  case 1:
    leds.breathing();
    break; // Wi-Fi conectado pero sin internet
  case 2:
    leds.on();
    break; // Wi-Fi + internet + mDNS OK
  }

  g_weight = fsr.getWeight();
  g_movementLevel = fsr.getMovementLevel();

  float movementPerSensor[FSR_SENSOR_COUNT];
  fsr.getMovementPerSensor(movementPerSensor);

  server.loop();

  if (server.hayClientesConectados())
  {
    Serial.println("✅ Cliente WebSocket conectado");
  }
  else
  {
    Serial.println("❌ No hay clientes WebSocket conectados");
  }

  delay(50);
}
