# Instrucciones para agregar soporte WebSocket

1. Instala la librería WebSockets para ESP32/ESP8266 desde el Gestor de Librerías de Arduino:
   - Nombre: `WebSocketsClient` (generalmente incluida en `arduinoWebSockets`)

2. El código modificará `Pulsera.ino` para enviar datos por WebSocket y permitirá configurar la IP del servidor desde el portal de WiFiManager.

3. Se agregará una variable global para la IP del servidor WebSocket y se guardará en la memoria del dispositivo.

4. Se modificará `WiFiManagerPulsera.h` para soportar el parámetro de IP.

---

Sigue las instrucciones del código para completar la integración si es necesario.
