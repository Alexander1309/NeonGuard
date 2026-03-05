import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';

/// Servicio para manejar notificaciones locales.
///
/// Funcionalidad principal:
/// - Inicializa flutter_local_notifications.
/// - Convierte un asset SVG a PNG temporal para usar como icono grande.
/// - Expone `showNotification` que acepta: `svgAssetPath`, `msg`, `repeat` y `seconds`.
///
/// Notas / limitaciones:
/// - El icono pequeño (status bar) usa el recurso por defecto `@mipmap/ic_launcher`.
/// - El modo repetición implementado aquí usa `Timer.periodic`, por lo que solo
///   repetirá mientras la app esté en primer o segundo plano (no garantiza ejecución
///   cuando la app es terminada). Para repetición fiable en background en Android,
///   usar alarmas nativas (android_alarm_manager_plus / WorkManager) o un servicio nativo.

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  Timer? _repeatTimer;

  /// Inicializa el plugin. Llamar desde `main()` antes de usar `showNotification`.
  Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestSoundPermission: true,
          requestBadgePermission: true,
          requestAlertPermission: true,
        );

    final InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: iosSettings,
    );

    await _plugin.initialize(
      settings,
      // onSelectNotification can ser agregado si se requiere navegación al tocar
      // la notificación.
    );
  }

  /// Muestra una notificación. Parámetros:
  /// - [svgAssetPath]: ruta del SVG dentro de assets (por ejemplo 'assets/icon.svg' o 'lib/assets/icon.svg').
  /// - [msg]: texto de la notificación.
  /// - [repeat]: si true, se repetirá cada [seconds] segundos (usa Timer mientras la app esté viva).
  /// - [seconds]: requerido si repeat == true.
  Future<void> showNotification({
    required String svgAssetPath,
    required String msg,
    required bool repeat,
    int? seconds,
    String? title,
  }) async {
    if (repeat && (seconds == null || seconds <= 0)) {
      throw ArgumentError('Si repeat es true debes pasar seconds > 0');
    }

    // Convierte asset de imagen (png/jpg) en un archivo temporal y úsalo como large icon / attachment.
    final String? pngPath = await _assetToImageFile(svgAssetPath);

    final AndroidNotificationDetails
    androidDetails = AndroidNotificationDetails(
      'neon_guard_channel',
      'NeonGuard',
      channelDescription: 'Canal principal de notificaciones',
      importance: Importance.max,
      priority: Priority.high,
      largeIcon: (pngPath != null) ? FilePathAndroidBitmap(pngPath) : null,
      // smallIcon debe referirse a un recurso drawable/mipmap válido; usamos el launcher por defecto
      // Si quieres un icono blanco para Android 8+, crea un drawable llamado ic_stat_icon
      // y cámbialo aquí: 'ic_stat_icon'
      // smallIcon: 'ic_stat_icon',
    );

    final DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      attachments: (pngPath != null)
          ? [DarwinNotificationAttachment(pngPath)]
          : null,
    );

    final NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
      macOS: iosDetails,
    );

    // función interna para mostrar una sola notificación
    Future<void> _showOnce() async {
      await _plugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title ?? 'NeonGuard',
        msg,
        platformDetails,
      );
    }

    // Si repeat false -> mostrar una sola vez
    if (!repeat) {
      await _showOnce();
      return;
    }

    // Si ya había un Timer de repetición, cancelarlo antes de crear otro
    _repeatTimer?.cancel();
    _repeatTimer = Timer.periodic(Duration(seconds: seconds!), (_) async {
      await _showOnce();
    });
  }

  /// Cancela la repetición si existe.
  void cancelRepeat() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  /// Convierte un asset de imagen (png/jpg) a un archivo temporal y devuelve la ruta.
  ///
  /// Nota: la conversión automática de SVG a PNG no está implementada aquí porque
  /// requiere rasterizar el SVG usando APIs de rendering dependientes del árbol
  /// de widgets o APIs internas de `flutter_svg`. Si pasas una ruta que termina
  /// en `.svg`, esta función devolverá null y la notificación usará el icono por defecto.
  Future<String?> _assetToImageFile(String assetPath) async {
    try {
      if (assetPath.toLowerCase().endsWith('.svg')) {
        // No convertimos SVG aquí; devolver null para usar el icono por defecto.
        return null;
      }

      final ByteData data = await rootBundle.load(assetPath);
      final Uint8List bytes = data.buffer.asUint8List();
      final Directory tempDir = await getTemporaryDirectory();
      final File file = File(
        '${tempDir.path}/notification_icon_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      return file.path;
    } catch (e) {
      return null;
    }
  }
}
