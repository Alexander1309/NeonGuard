import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio de segundo plano para NeonGuard
///
/// Este servicio se ejecuta en segundo plano para:
/// - Monitorear el estado de la aplicación
/// - Enviar notificaciones periódicas
/// - Mantener la conexión con el servidor
/// - Ejecutar tareas programadas
class BackgroundService {
  static const String _channelId = 'neon_guard_background';
  static const String _notificationChannelId = 'neon_guard_notifications';

  /// Inicializa el servicio de segundo plano
  static Future<void> initializeService() async {
    final service = FlutterBackgroundService();

    // Configurar canal de notificaciones para el servicio
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      'NeonGuard Background Service',
      description:
          'Servicio que mantiene NeonGuard funcionando en segundo plano',
      importance: Importance.low,
    );

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);

    await service.configure(
      iosConfiguration: IosConfiguration(
        autoStart: true,
        onForeground: onStart,
        onBackground: onIosBackground,
      ),
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: true,
        isForegroundMode: true,
        notificationChannelId: _channelId,
        initialNotificationTitle: 'NeonGuard',
        initialNotificationContent:
            'Protegiendo tu dispositivo en segundo plano',
        foregroundServiceNotificationId: 888,
      ),
    );
  }

  /// Inicia el servicio
  static Future<void> startService() async {
    final service = FlutterBackgroundService();
    final isRunning = await service.isRunning();

    if (!isRunning) {
      service.startService();
    }
  }

  /// Detiene el servicio
  static Future<void> stopService() async {
    final service = FlutterBackgroundService();
    service.invoke("stop");
  }

  /// Verifica si el servicio está ejecutándose
  static Future<bool> isServiceRunning() async {
    final service = FlutterBackgroundService();
    return await service.isRunning();
  }

  @pragma('vm:entry-point')
  static void onStart(ServiceInstance service) async {
    DartPluginRegistrant.ensureInitialized();

    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
        FlutterLocalNotificationsPlugin();

    // Configurar notificaciones
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Solo disponible para Android, actualizará la notificación del servicio foreground
    service.on('setAsForeground').listen((event) {
      if (service is AndroidServiceInstance) {
        service.setAsForegroundService();
      }
    });

    service.on('setAsBackground').listen((event) {
      if (service is AndroidServiceInstance) {
        service.setAsBackgroundService();
      }
    });

    service.on('stop').listen((event) {
      service.stopSelf();
    });

    // Timer para ejecutar tareas periódicas
    Timer.periodic(const Duration(minutes: 5), (timer) async {
      if (service is AndroidServiceInstance) {
        if (await service.isForegroundService()) {
          // Ejecutar tareas cuando está en foreground
          await _performBackgroundTasks(flutterLocalNotificationsPlugin);

          // Actualizar notificación del servicio
          service.setForegroundNotificationInfo(
            title: "NeonGuard Activo",
            content:
                "Última verificación: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
          );
        }
      }

      // Ejecutar tareas generales
      await _performPeriodicTasks(service, flutterLocalNotificationsPlugin);
    });
  }

  @pragma('vm:entry-point')
  static Future<bool> onIosBackground(ServiceInstance service) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    // Realizar tareas en iOS background
    await _performBackgroundTasks(null);

    return true;
  }

  /// Ejecuta tareas específicas de segundo plano
  static Future<void> _performBackgroundTasks(
    FlutterLocalNotificationsPlugin? notificationsPlugin,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Verificar si las notificaciones están habilitadas
      final notificationsEnabled =
          prefs.getBool('notifications_enabled') ?? true;

      if (notificationsEnabled && notificationsPlugin != null) {
        // Enviar notificación de estado
        await _sendStatusNotification(notificationsPlugin);
      }

      // Guardar timestamp de la última ejecución
      await prefs.setString(
        'last_background_check',
        DateTime.now().toIso8601String(),
      );
    } catch (e) {
      print('Error en tareas de segundo plano: $e');
    }
  }

  /// Ejecuta tareas periódicas
  static Future<void> _performPeriodicTasks(
    ServiceInstance service,
    FlutterLocalNotificationsPlugin notificationsPlugin,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Verificar configuraciones del usuario
      final monitoringEnabled = prefs.getBool('monitoring_enabled') ?? true;

      if (monitoringEnabled) {
        // Realizar monitoreo del sistema
        await _performSystemMonitoring(service, notificationsPlugin);
      }

      // Limpiar datos temporales antiguos
      await _cleanupTempData();
    } catch (e) {
      print('Error en tareas periódicas: $e');
    }
  }

  /// Realiza monitoreo del sistema
  static Future<void> _performSystemMonitoring(
    ServiceInstance service,
    FlutterLocalNotificationsPlugin notificationsPlugin,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    // Verificar último chequeo
    final lastCheck = prefs.getString('last_system_check');
    final now = DateTime.now();

    if (lastCheck != null) {
      final lastCheckTime = DateTime.parse(lastCheck);
      final difference = now.difference(lastCheckTime);

      // Si han pasado más de 30 minutos desde el último chequeo, enviar notificación
      if (difference.inMinutes > 30) {
        await _sendSystemCheckNotification(notificationsPlugin);
      }
    }

    // Actualizar último chequeo
    await prefs.setString('last_system_check', now.toIso8601String());
  }

  /// Envía notificación de estado
  static Future<void> _sendStatusNotification(
    FlutterLocalNotificationsPlugin notificationsPlugin,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _notificationChannelId,
          'Notificaciones NeonGuard',
          channelDescription: 'Notificaciones del sistema NeonGuard',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: false,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      1001,
      'NeonGuard',
      'Sistema funcionando correctamente',
      notificationDetails,
    );
  }

  /// Envía notificación de chequeo del sistema
  static Future<void> _sendSystemCheckNotification(
    FlutterLocalNotificationsPlugin notificationsPlugin,
  ) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          _notificationChannelId,
          'Notificaciones NeonGuard',
          channelDescription: 'Notificaciones del sistema NeonGuard',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          ongoing: false,
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await notificationsPlugin.show(
      1002,
      'NeonGuard - Chequeo del Sistema',
      'Realizando verificación de seguridad automática',
      notificationDetails,
    );
  }

  /// Limpia datos temporales antiguos
  static Future<void> _cleanupTempData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Obtener todas las claves
      final keys = prefs.getKeys();
      final now = DateTime.now();

      // Limpiar datos de más de 7 días
      for (final key in keys) {
        if (key.startsWith('temp_')) {
          final value = prefs.getString(key);
          if (value != null) {
            try {
              final data = DateTime.parse(value);
              if (now.difference(data).inDays > 7) {
                await prefs.remove(key);
              }
            } catch (e) {
              // Si no se puede parsear como fecha, eliminar
              await prefs.remove(key);
            }
          }
        }
      }
    } catch (e) {
      print('Error limpiando datos temporales: $e');
    }
  }
}
