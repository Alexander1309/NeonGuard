import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/metrics.dart';

class ApiService {
  // Singleton instance
  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal() {
    // Fire-and-forget initialization (load saved URL)
    _initCompleter = Completer<void>();
    _init();
  }

  Future<void> _init() async {
    await loadWsUrl();
    if (!(_initCompleter?.isCompleted ?? true)) {
      _initCompleter?.complete();
    }
  }

  Completer<void>? _initCompleter;
  // ---- Login/Register (simulado) ----
  final Map<String, String> _fakeUsers = {"neonguard@gmail.com": "1234"};

  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    return _fakeUsers[email] == password;
  }

  Future<bool> register(String name, String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    if (_fakeUsers.containsKey(email)) return false;
    _fakeUsers[email] = password;
    return true;
  }

  // ---- WebSocket ----
  WebSocketChannel? _channel;
  StreamSubscription? _wsSubscription;
  final _metricsCtrl = StreamController<Metrics>.broadcast();

  Stream<Metrics> get metricsStream => _metricsCtrl.stream;
  final ValueNotifier<bool> wsConnected = ValueNotifier<bool>(false);

  // URL configurable para el WebSocket (se puede guardar en SharedPreferences)
  String wsUrl = 'ws://192.168.0.50:81';
  static const String _prefsKeyWsUrl = 'neonguard_ws_url';

  Future<void> loadWsUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      wsUrl = prefs.getString(_prefsKeyWsUrl) ?? wsUrl;
    } catch (_) {
      // ignore errores de preferencia
    }
  }

  Future<void> saveWsUrl(String url) async {
    wsUrl = url;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKeyWsUrl, url);
    } catch (_) {
      // ignore errores
    }
  }

  void connectWebSocket() {
    if (_channel != null) return;
    wsConnected.value = false; // Inicialmente desconectado
    // Asegura que la URL guardada se haya cargado antes de conectar
    if (_initCompleter != null) {
      try {
        _initCompleter!.future.timeout(const Duration(seconds: 2));
      } catch (_) {
        // Ignorar timeout; intentaremos conectar con el wsUrl actual
      }
    }
    try {
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
    } catch (e) {
      // Si la URL no es válida o falla la conexión inmediata
      wsConnected.value = false;
      _metricsCtrl.add(
        Metrics(
          bpm: 0,
          spo2: 0,
          anomaly: 0,
          connected: false,
          weight: 0,
          movement: 0,
          promedio: 0,
        ),
      );
      _channel = null;
      return;
    }
    _wsSubscription = _channel!.stream.listen(
      (message) {
        bool datosValidos = false;
        try {
          final data = json.decode(message);
          // Considera conectado solo si hay datos útiles
          if ((data is Map) &&
              (data.containsKey('puls') || data.containsKey('oxigenacion'))) {
            datosValidos = true;
          }
        } catch (_) {}
        if (datosValidos && !wsConnected.value) {
          wsConnected.value = true;
        }
        _handleWebSocketMessage(message);
      },
      onError: (e) {
        wsConnected.value = false;
        _metricsCtrl.add(
          Metrics(
            bpm: 0,
            spo2: 0,
            anomaly: 0,
            connected: false,
            weight: 0,
            movement: 0,
            promedio: 0,
          ),
        );
        _channel = null;
      },
      onDone: () {
        wsConnected.value = false;
        _metricsCtrl.add(
          Metrics(
            bpm: 0,
            spo2: 0,
            anomaly: 0,
            connected: false,
            weight: 0,
            movement: 0,
            promedio: 0,
          ),
        );
        _channel = null;
      },
    );
  }

  void disconnectWebSocket() {
    wsConnected.value = false;
    _wsSubscription?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  void calibrateSensor() {
    _channel?.sink.add('calibrate');
  }

  void _handleWebSocketMessage(dynamic message) {
    try {
      final data = json.decode(message);
      _metricsCtrl.add(Metrics.fromJson(data));
    } catch (_) {
      // Si el mensaje no es JSON, ignora
    }
  }

  Future<Metrics> getLatestMetrics() async {
    // Ahora solo espera el siguiente dato del stream
    if (_channel != null) {
      return await metricsStream.first;
    }
    // Si no hay conexión, retorna datos vacíos
    return Metrics(
      bpm: 0,
      spo2: 0,
      anomaly: 0,
      connected: false,
      weight: 0,
      movement: 0,
      promedio: 0,
    );
  }

  Future<bool> calibrate() async {
    if (_channel != null) {
      calibrateSensor();
      return true;
    }
    return false;
  }

  void dispose() {
    _metricsCtrl.close();
    _wsSubscription?.cancel();
    _channel?.sink.close();
  }
}
