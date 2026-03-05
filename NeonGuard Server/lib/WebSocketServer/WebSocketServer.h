#ifndef WEBSOCKET_SERVER_H
#define WEBSOCKET_SERVER_H

#include <WebSocketsServer.h>
#include <ArduinoJson.h>
#include "Global.h"
#include "FsrSensor.h"

class WebSocketServer
{
public:
	WebSocketServer(FsrSensor &fsrRef, uint16_t port = 81);
	void begin();
	void loop();
	bool hayClientesConectados();

private:
	WebSocketsServer webSocket;
	FsrSensor &fsr;

	// Variables para detectar cambios
	float last_weight = 0;
	int last_movement = 0;
	int last_puls = 0;
	int last_oxigenacion = 0;
	float last_promedio = 0;
	bool last_anomalia = false;
	bool last_pulseraConectada = false;

	void enviarDatos(uint8_t clientID);
	void calibrarSensor(uint8_t clientID);
	void enviarSiHayCambios();
	void actualizarYEnviarDatosDesdeJson(const char *json, size_t length);
	void procesarDatosPulsera(const char *json, size_t length);
};

#endif
