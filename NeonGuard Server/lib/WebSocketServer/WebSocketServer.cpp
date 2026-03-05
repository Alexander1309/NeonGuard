#include "WebSocketServer.h"
#include <ArduinoJson.h>

WebSocketServer::WebSocketServer(FsrSensor &fsrRef, uint16_t port)
    : fsr(fsrRef), webSocket(port) {}

void WebSocketServer::begin()
{
    webSocket.begin();
    webSocket.onEvent([this](uint8_t clientID, WStype_t type, uint8_t *payload, size_t length)
                      {
        if (type == WStype_TEXT) {
            String mensaje = String((char*)payload);
            if (mensaje == "get_data") {
                enviarDatos(clientID);
            } else if (mensaje == "calibrate") {
                calibrarSensor(clientID);
            } else if (mensaje.startsWith("pulsera_data:")) {
                // Comando específico para datos de la pulsera
                procesarDatosPulsera((char*)payload, length);
            } else {
                // Intenta interpretar el mensaje como JSON
                // Primero verifica si contiene campos específicos de pulsera
                if (mensaje.indexOf("puls") != -1 || mensaje.indexOf("oxigenacion") != -1) {
                    procesarDatosPulsera((char*)payload, length);
                } else {
                    // Actualización general de datos
                    actualizarYEnviarDatosDesdeJson((char*)payload, length);
                }
            }
        } });
    Serial.println("📡 WebSocket iniciado en puerto 81");
}

void WebSocketServer::loop()
{
    static unsigned long lastSendTime = 0;
    const unsigned long sendInterval = 5000;

    webSocket.loop();
    enviarSiHayCambios();

    if (millis() - lastSendTime >= sendInterval)
    {
        lastSendTime = millis();
        // Reutiliza el método de envío a todos los clientes
        StaticJsonDocument<128> doc;
        doc["weight"] = g_weight;
        doc["movement"] = g_movementLevel;
        doc["puls"] = g_puls;
        doc["oxigenacion"] = g_oxigenacion;
        doc["promedio"] = g_promedio;
        doc["anomalia"] = g_anomalia;
        doc["pulseraConectada"] = g_pulseraConectada;

        String json;
        serializeJson(doc, json);
        webSocket.broadcastTXT(json);
        Serial.println("Datos enviados por timer de 5 segundos");
    }
}

bool WebSocketServer::hayClientesConectados()
{
    for (uint8_t i = 0; i < webSocket.connectedClients(); i++)
    {
        if (webSocket.remoteIP(i))
        {
            return true;
        }
    }
    return false;
}

void WebSocketServer::enviarSiHayCambios()
{
    if (
        g_weight != last_weight ||
        g_movementLevel != last_movement ||
        g_puls != last_puls ||
        g_oxigenacion != last_oxigenacion ||
        g_promedio != last_promedio ||
        g_anomalia != last_anomalia ||
        g_pulseraConectada != last_pulseraConectada)
    {
        last_weight = g_weight;
        last_movement = g_movementLevel;
        last_puls = g_puls;
        last_oxigenacion = g_oxigenacion;
        last_promedio = g_promedio;
        last_anomalia = g_anomalia;
        last_pulseraConectada = g_pulseraConectada;

        StaticJsonDocument<128> doc;
        doc["weight"] = g_weight;
        doc["movement"] = g_movementLevel;
        doc["puls"] = g_puls;
        doc["oxigenacion"] = g_oxigenacion;
        doc["promedio"] = g_promedio;
        doc["anomalia"] = g_anomalia;
        doc["pulseraConectada"] = g_pulseraConectada;

        String json;
        serializeJson(doc, json);
        webSocket.broadcastTXT(json);
        Serial.println("Datos enviados automáticamente por cambio");
    }
}

void WebSocketServer::enviarDatos(uint8_t clientID)
{
    StaticJsonDocument<128> doc;
    doc["weight"] = g_weight;
    doc["movement"] = g_movementLevel;
    doc["puls"] = g_puls;
    doc["oxigenacion"] = g_oxigenacion;
    doc["promedio"] = g_promedio;
    doc["anomalia"] = g_anomalia;
    doc["pulseraConectada"] = g_pulseraConectada;

    String json;
    serializeJson(doc, json);
    webSocket.sendTXT(clientID, json);
    Serial.println("Datos Enviados");
}

void WebSocketServer::calibrarSensor(uint8_t clientID)
{
    fsr.calibrate(100, 10);

    StaticJsonDocument<64> doc;
    doc["status"] = "✅ Calibración completada";
    String json;
    serializeJson(doc, json);
    webSocket.sendTXT(clientID, json);

    Serial.println("FSR calibrado y confirmación enviada al cliente");
}

// Nuevo método para actualizar y enviar datos desde un JSON recibido
void WebSocketServer::actualizarYEnviarDatosDesdeJson(const char *json, size_t length)
{
    StaticJsonDocument<256> doc;
    DeserializationError error = deserializeJson(doc, json, length);
    if (error)
    {
        Serial.println("❌ Error al deserializar JSON recibido");
        return;
    }

    // Solo actualiza si existen los campos
    if (doc.containsKey("weight"))
        g_weight = doc["weight"];
    if (doc.containsKey("movement"))
        g_movementLevel = doc["movement"];
    if (doc.containsKey("puls"))
        g_puls = doc["puls"];
    if (doc.containsKey("oxigenacion"))
        g_oxigenacion = doc["oxigenacion"];
    if (doc.containsKey("promedio"))
        g_promedio = doc["promedio"];
    if (doc.containsKey("anomalia"))
        g_anomalia = doc["anomalia"];
    if (doc.containsKey("pulseraConectada"))
        g_pulseraConectada = doc["pulseraConectada"];

    // Actualiza los valores previos
    last_weight = g_weight;
    last_movement = g_movementLevel;
    last_puls = g_puls;
    last_oxigenacion = g_oxigenacion;
    last_promedio = g_promedio;
    last_anomalia = g_anomalia;
    last_pulseraConectada = g_pulseraConectada;

    // Envía a todos los clientes
    StaticJsonDocument<128> outDoc;
    outDoc["weight"] = g_weight;
    outDoc["movement"] = g_movementLevel;
    outDoc["puls"] = g_puls;
    outDoc["oxigenacion"] = g_oxigenacion;
    outDoc["promedio"] = g_promedio;
    outDoc["anomalia"] = g_anomalia;
    outDoc["pulseraConectada"] = g_pulseraConectada;

    String outJson;
    serializeJson(outDoc, outJson);
    webSocket.broadcastTXT(outJson);
    Serial.println("Datos actualizados desde JSON y enviados a clientes");
}

// Método específico para procesar datos de la pulsera
void WebSocketServer::procesarDatosPulsera(const char *json, size_t length)
{
    // Busca el JSON después del prefijo "pulsera_data:"
    const char *jsonStart = strstr(json, "{");
    if (!jsonStart)
    {
        // Si no hay "{", intenta procesar el mensaje completo como JSON
        jsonStart = json;
    }

    StaticJsonDocument<256> doc;
    DeserializationError error = deserializeJson(doc, jsonStart);
    if (error)
    {
        Serial.print("❌ Error al deserializar datos de pulsera: ");
        Serial.println(error.c_str());
        return;
    }

    bool datosActualizados = false;

    // Procesa específicamente los datos vitales de la pulsera
    if (doc.containsKey("puls"))
    {
        int nuevoPuls = doc["puls"];
        if (nuevoPuls != g_puls)
        {
            g_puls = nuevoPuls;
            datosActualizados = true;
            Serial.print("💓 Pulso actualizado: ");
            Serial.println(g_puls);
        }
    }

    if (doc.containsKey("oxigenacion"))
    {
        int nuevaOxigenacion = doc["oxigenacion"];
        if (nuevaOxigenacion != g_oxigenacion)
        {
            g_oxigenacion = nuevaOxigenacion;
            datosActualizados = true;
            Serial.print("🫁 Oxigenación actualizada: ");
            Serial.println(g_oxigenacion);
        }
    }

    if (doc.containsKey("promedio"))
    {
        float nuevoPromedio = doc["promedio"];
        if (nuevoPromedio != g_promedio)
        {
            g_promedio = nuevoPromedio;
            datosActualizados = true;
            Serial.print("📊 Promedio actualizado: ");
            Serial.println(g_promedio);
        }
    }

    if (doc.containsKey("anomalia"))
    {
        bool nuevaAnomalia = doc["anomalia"];
        if (nuevaAnomalia != g_anomalia)
        {
            g_anomalia = nuevaAnomalia;
            datosActualizados = true;
            Serial.print("⚠️ Estado de anomalía: ");
            Serial.println(g_anomalia ? "DETECTADA" : "NORMAL");
        }
    }

    // Actualiza el estado de conexión de la pulsera
    if (doc.containsKey("pulseraConectada"))
    {
        bool estadoConexion = doc["pulseraConectada"];
        if (estadoConexion != g_pulseraConectada)
        {
            g_pulseraConectada = estadoConexion;
            datosActualizados = true;
            Serial.print("📶 Estado pulsera: ");
            Serial.println(g_pulseraConectada ? "CONECTADA" : "DESCONECTADA");
        }
    }
    else
    {
        // Si recibimos datos de la pulsera, asumimos que está conectada
        if (!g_pulseraConectada)
        {
            g_pulseraConectada = true;
            datosActualizados = true;
            Serial.println("📶 Pulsera marcada como CONECTADA por recepción de datos");
        }
    }

    // Si hubo cambios, envía los datos actualizados a todos los clientes
    if (datosActualizados)
    {
        StaticJsonDocument<128> outDoc;
        outDoc["weight"] = g_weight;
        outDoc["movement"] = g_movementLevel;
        outDoc["puls"] = g_puls;
        outDoc["oxigenacion"] = g_oxigenacion;
        outDoc["promedio"] = g_promedio;
        outDoc["anomalia"] = g_anomalia;
        outDoc["pulseraConectada"] = g_pulseraConectada;

        String outJson;
        serializeJson(outDoc, outJson);
        webSocket.broadcastTXT(outJson);
        Serial.println("📡 Datos de pulsera enviados a todos los clientes");

        // Actualiza las variables de comparación
        last_puls = g_puls;
        last_oxigenacion = g_oxigenacion;
        last_promedio = g_promedio;
        last_anomalia = g_anomalia;
        last_pulseraConectada = g_pulseraConectada;
    }
}
