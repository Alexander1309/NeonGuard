# Mantener clases de OkHttp (usado por muchas librerías de WebSocket)
-keep class okhttp3.** { *; }
-keep interface okhttp3.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**

# Si usas java_websocket
-keep class org.java_websocket.** { *; }

# (Opcional) Mantener tus modelos si serializas/deserializas
# -keep class com.example.neon_guard_app.modelos.** { *; }
