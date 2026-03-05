#include "NetworkManager.h"

NetworkManager::NetworkManager(ChameleonLedController &ledObj)
		: leds(ledObj), buttonPressTime(0), waitingForHold(false)
{
}

void NetworkManager::begin()
{
	pinMode(PIN_BOTON_RESET, INPUT);

	WiFiManager wifiManager;
	// Leer valores guardados de IP estática (si existen)
	Preferences preferences;
	preferences.begin("wifi", true);
	String savedIP = preferences.getString("sta_ip", "");
	String savedGW = preferences.getString("sta_gw", "");
	String savedSN = preferences.getString("sta_sn", "");
	String savedDNS = preferences.getString("sta_dns", "");
	preferences.end();

	// Si hay valores guardados, aplicarlos antes del autoConnect
	if (savedIP.length() > 0)
	{
		IPAddress staticIP, gateway, subnet, dns;
		staticIP.fromString(savedIP);
		gateway.fromString(savedGW);
		subnet.fromString(savedSN);
		dns.fromString(savedDNS);
		wifiManager.setSTAStaticIPConfig(staticIP, gateway, subnet, dns);
		Serial.println("🔧 Usando IP estática guardada: " + savedIP);
	}

	// Añadir parámetros personalizados al portal para que el usuario pueda cambiar IP/gateway/subnet/dns
	WiFiManagerParameter custom_ip("ip", "Static IP", savedIP.c_str(), 16);
	WiFiManagerParameter custom_gw("gw", "Gateway", savedGW.c_str(), 16);
	WiFiManagerParameter custom_sn("sn", "Subnet", savedSN.c_str(), 16);
	WiFiManagerParameter custom_dns("dns", "DNS", savedDNS.c_str(), 16);

	wifiManager.addParameter(&custom_ip);
	wifiManager.addParameter(&custom_gw);
	wifiManager.addParameter(&custom_sn);
	wifiManager.addParameter(&custom_dns);

	if (!wifiManager.autoConnect(SSID_APT, PASS_APT))
	{
		Serial.println("❌ No se pudo conectar. Reiniciando...");
		delay(3000);
		ESP.restart();
	}

	Serial.println("✅ Conectado a Wi-Fi");
	Serial.print("📡 IP local: ");
	Serial.println(WiFi.localIP());

	ipLocal = WiFi.localIP().toString();
	ipGateway = WiFi.gatewayIP().toString();

	// Guardar SSID/PASS y parámetros de IP estática en memoria flash
	String newIP = custom_ip.getValue();
	String newGW = custom_gw.getValue();
	String newSN = custom_sn.getValue();
	String newDNS = custom_dns.getValue();

	Preferences preferencesSave;
	preferencesSave.begin("wifi", false);
	preferencesSave.putString("ssid", WiFi.SSID());
	preferencesSave.putString("pass", WiFi.psk());
	// Si el usuario dejó campos vacíos, no sobreescribimos
	if (newIP.length() > 0)
		preferencesSave.putString("sta_ip", newIP);
	if (newGW.length() > 0)
		preferencesSave.putString("sta_gw", newGW);
	if (newSN.length() > 0)
		preferencesSave.putString("sta_sn", newSN);
	if (newDNS.length() > 0)
		preferencesSave.putString("sta_dns", newDNS);
	preferencesSave.end();

	// Si la IP estática cambió, avisar que se debe reiniciar para aplicar
	if (newIP.length() > 0 && newIP != savedIP)
	{
		Serial.println("⚠️ Nuevos valores de IP/Gateway/Subnet/DNS guardados. Reinicie el dispositivo para aplicar la IP estática.");
	}
}

void NetworkManager::showStoredCredentials()
{
	Preferences preferences;
	preferences.begin("wifi", true);
	String ssid = preferences.getString("ssid", "No SSID");
	String pass = preferences.getString("pass", "No PASS");
	preferences.end();

	Serial.println("📂 Credenciales guardadas:");
	Serial.println("SSID: " + ssid);
	Serial.println("PASS: " + pass);
}

void NetworkManager::handleWiFiResetTriggers()
{
	if (Serial.available())
	{
		String input = Serial.readStringUntil('\n');
		input.trim();
		if (input == "-1")
		{
			resetWiFiCredentials();
		}
	}

	checkResetButton();
}

uint8_t NetworkManager::checkNetworkStatus()
{
	// 0 → AP activo (modo configuración)
	if (WiFi.getMode() == WIFI_AP || WiFi.getMode() == WIFI_AP_STA)
	{
		return 0;
	}

	// 1 → conectado a Wi-Fi pero sin internet
	if (WiFi.status() == WL_CONNECTED)
	{
		IPAddress testIP; // <-- Declaramos IPAddress aquí
		// Intenta resolver un host para comprobar internet
		if (WiFi.hostByName("google.com", testIP))
		{
			return 2; // Wi-Fi con internet
		}
		return 1; // Wi-Fi sin internet
	}

	return 0;
}

void NetworkManager::checkResetButton()
{
	if (digitalRead(PIN_BOTON_RESET) == HIGH)
	{
		if (!waitingForHold)
		{
			buttonPressTime = millis();
			waitingForHold = true;
		}
		else if (millis() - buttonPressTime >= RESET_HOLD_TIME)
		{
			Serial.println("🧼 Botón mantenido 5s. Borrando configuración Wi-Fi...");
			resetWiFiCredentials();
		}
	}
	else
	{
		waitingForHold = false;
		buttonPressTime = 0;
	}
}

void NetworkManager::resetWiFiCredentials()
{
	Serial.println("🧹 Borrando configuraciones guardadas...");

	WiFiManager wifiManager;
	wifiManager.resetSettings();

	Preferences preferences;
	preferences.begin("wifi", false);
	preferences.clear();
	preferences.end();

	preferences.begin("boot", false);
	preferences.clear();
	preferences.end();

	delay(1500);
	ESP.restart();
}
