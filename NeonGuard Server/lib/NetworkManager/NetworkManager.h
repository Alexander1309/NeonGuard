#ifndef NETWORK_MANAGER_H
#define NETWORK_MANAGER_H

#include <WiFi.h>
#include <WiFiManager.h>
#include <Preferences.h>
#include <Arduino.h>
#include "Config.h"
#include "Global.h"
#include "ChameleonLedController.h"

class NetworkManager
{
public:
	// Recibimos referencia al objeto LED en el constructor
	NetworkManager(ChameleonLedController &ledObj);

	void begin();										// Iniciar conexión Wi-Fi y mDNS
	void showStoredCredentials();		// Mostrar SSID/PASS almacenados
	void handleWiFiResetTriggers(); // Verifica botón o serial
	uint8_t checkNetworkStatus();		// Verifica estado de la red

private:
	ChameleonLedController &leds; // Referencia al LED

	unsigned long buttonPressTime;
	bool waitingForHold;

	void checkResetButton();		 // Verifica si se mantiene el botón
	void resetWiFiCredentials(); // Borra credenciales y reinicia
};

#endif
