import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/background_service_simple.dart' as bg;
import '../services/permission_service.dart';

class BackgroundSettingsScreen extends StatefulWidget {
  const BackgroundSettingsScreen({super.key});

  @override
  State<BackgroundSettingsScreen> createState() =>
      _BackgroundSettingsScreenState();
}

class _BackgroundSettingsScreenState extends State<BackgroundSettingsScreen> {
  bool _isBackgroundServiceEnabled = false;
  bool _isNotificationsEnabled = true;
  bool _isMonitoringEnabled = true;
  bool _isServiceRunning = false;
  Map<String, bool> _permissionStatus = {};

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _checkServiceStatus();
    _checkPermissions();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isBackgroundServiceEnabled =
          prefs.getBool('background_service_enabled') ?? true;
      _isNotificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      _isMonitoringEnabled = prefs.getBool('monitoring_enabled') ?? true;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      'background_service_enabled',
      _isBackgroundServiceEnabled,
    );
    await prefs.setBool('notifications_enabled', _isNotificationsEnabled);
    await prefs.setBool('monitoring_enabled', _isMonitoringEnabled);
  }

  Future<void> _checkServiceStatus() async {
    final isRunning = await bg.BackgroundService.isServiceRunning();
    setState(() {
      _isServiceRunning = isRunning;
    });
  }

  Future<void> _checkPermissions() async {
    final status = await PermissionService.getPermissionStatus();
    setState(() {
      _permissionStatus = status;
    });
  }

  Future<void> _toggleBackgroundService(bool value) async {
    setState(() {
      _isBackgroundServiceEnabled = value;
    });

    if (value) {
      // Verificar permisos antes de iniciar
      final allPermissionsGranted =
          await PermissionService.areAllPermissionsGranted();
      if (!allPermissionsGranted) {
        await PermissionService.showPermissionExplanationDialog(context);
        await _checkPermissions();
        return;
      }

      await bg.BackgroundService.startService();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Servicio de segundo plano iniciado')),
      );
    } else {
      await bg.BackgroundService.stopService();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Servicio de segundo plano detenido')),
      );
    }

    await _saveSettings();
    await _checkServiceStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración de Segundo Plano'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Estado del servicio
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estado del Servicio',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        _isServiceRunning ? Icons.check_circle : Icons.cancel,
                        color: _isServiceRunning ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _isServiceRunning ? 'Ejecutándose' : 'Detenido',
                        style: TextStyle(
                          color: _isServiceRunning ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Configuraciones principales
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configuraciones',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  SwitchListTile(
                    title: const Text('Servicio de Segundo Plano'),
                    subtitle: const Text(
                      'Mantiene NeonGuard activo cuando la app está cerrada',
                    ),
                    value: _isBackgroundServiceEnabled,
                    onChanged: _toggleBackgroundService,
                  ),

                  SwitchListTile(
                    title: const Text('Notificaciones'),
                    subtitle: const Text(
                      'Permite recibir alertas y notificaciones',
                    ),
                    value: _isNotificationsEnabled,
                    onChanged: (value) async {
                      setState(() {
                        _isNotificationsEnabled = value;
                      });
                      await _saveSettings();
                    },
                  ),

                  SwitchListTile(
                    title: const Text('Monitoreo del Sistema'),
                    subtitle: const Text(
                      'Realiza verificaciones periódicas de seguridad',
                    ),
                    value: _isMonitoringEnabled,
                    onChanged: (value) async {
                      setState(() {
                        _isMonitoringEnabled = value;
                      });
                      await _saveSettings();
                    },
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Estado de permisos
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Permisos',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  _buildPermissionRow(
                    'Notificaciones',
                    _permissionStatus['notifications'] ?? false,
                  ),
                  _buildPermissionRow(
                    'Optimización de Batería',
                    _permissionStatus['batteryOptimization'] ?? false,
                  ),
                  _buildPermissionRow(
                    'Ventana del Sistema',
                    _permissionStatus['systemAlertWindow'] ?? false,
                  ),

                  const SizedBox(height: 16),

                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        await PermissionService.requestAllPermissions();
                        await _checkPermissions();
                      },
                      child: const Text('Solicitar Permisos'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Información adicional
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Información',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'El servicio de segundo plano permite que NeonGuard continúe '
                    'protegiendo tu dispositivo incluso cuando la aplicación no está '
                    'abierta. Esto incluye monitoreo de seguridad, notificaciones '
                    'automáticas y tareas de mantenimiento.',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Para un funcionamiento óptimo, asegúrate de conceder todos '
                    'los permisos necesarios y deshabilitar la optimización de '
                    'batería para esta aplicación.',
                    style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await _checkServiceStatus();
          await _checkPermissions();
        },
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildPermissionRow(String title, bool granted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 14))),
          Text(
            granted ? 'Concedido' : 'Denegado',
            style: TextStyle(
              fontSize: 12,
              color: granted ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
