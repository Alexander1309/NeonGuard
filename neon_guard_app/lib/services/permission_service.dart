import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

/// Servicio para manejar permisos necesarios para la ejecución en segundo plano
class PermissionService {
  /// Solicita todos los permisos necesarios para el funcionamiento en segundo plano
  static Future<bool> requestAllPermissions() async {
    Map<Permission, PermissionStatus> permissions = await [
      Permission.notification,
      Permission.systemAlertWindow,
      Permission.ignoreBatteryOptimizations,
    ].request();

    bool allGranted = true;

    // Verificar que todos los permisos fueron concedidos
    permissions.forEach((permission, status) {
      if (status != PermissionStatus.granted) {
        allGranted = false;
        debugPrint('Permiso ${permission.toString()} no concedido: $status');
      }
    });

    return allGranted;
  }

  /// Verifica si todos los permisos necesarios están concedidos
  static Future<bool> areAllPermissionsGranted() async {
    final notificationStatus = await Permission.notification.status;
    final batteryOptStatus = await Permission.ignoreBatteryOptimizations.status;
    final systemAlertStatus = await Permission.systemAlertWindow.status;

    return notificationStatus.isGranted &&
        batteryOptStatus.isGranted &&
        systemAlertStatus.isGranted;
  }

  /// Solicita permiso específico para notificaciones
  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  /// Solicita permiso para ignorar optimizaciones de batería
  static Future<bool> requestBatteryOptimizationPermission() async {
    final status = await Permission.ignoreBatteryOptimizations.request();
    return status.isGranted;
  }

  /// Solicita permiso para ventana de sistema (overlay)
  static Future<bool> requestSystemAlertWindowPermission() async {
    final status = await Permission.systemAlertWindow.request();
    return status.isGranted;
  }

  /// Muestra diálogo explicativo para permisos
  static Future<void> showPermissionExplanationDialog(
    BuildContext context,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permisos Necesarios'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text(
                  'NeonGuard necesita los siguientes permisos para funcionar correctamente en segundo plano:',
                ),
                SizedBox(height: 10),
                Text('• Notificaciones: Para enviarte alertas importantes'),
                Text('• Optimización de batería: Para mantener la app activa'),
                Text('• Ventana del sistema: Para mostrar alertas urgentes'),
                SizedBox(height: 10),
                Text(
                  'Estos permisos son necesarios para proteger tu dispositivo de manera continua.',
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            ElevatedButton(
              child: const Text('Conceder Permisos'),
              onPressed: () async {
                Navigator.of(context).pop();
                await requestAllPermissions();
              },
            ),
          ],
        );
      },
    );
  }

  /// Verifica estado individual de permisos
  static Future<Map<String, bool>> getPermissionStatus() async {
    return {
      'notifications': await Permission.notification.isGranted,
      'batteryOptimization':
          await Permission.ignoreBatteryOptimizations.isGranted,
      'systemAlertWindow': await Permission.systemAlertWindow.isGranted,
    };
  }

  /// Abre configuración de la aplicación para permisos manuales
  static Future<bool> openAppSettings() async {
    return await openAppSettings();
  }
}
