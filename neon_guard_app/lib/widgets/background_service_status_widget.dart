import 'package:flutter/material.dart';
import '../services/background_service_simple.dart' as bg;

/// Widget que muestra el estado del servicio de segundo plano
class BackgroundServiceStatusWidget extends StatefulWidget {
  const BackgroundServiceStatusWidget({super.key});

  @override
  State<BackgroundServiceStatusWidget> createState() =>
      _BackgroundServiceStatusWidgetState();
}

class _BackgroundServiceStatusWidgetState
    extends State<BackgroundServiceStatusWidget> {
  bool _isServiceRunning = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkServiceStatus();
  }

  Future<void> _checkServiceStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final isRunning = await bg.BackgroundService.isServiceRunning();
      setState(() {
        _isServiceRunning = isRunning;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isServiceRunning = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, '/background-settings');
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icono de estado
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isLoading
                      ? Colors.grey.shade300
                      : (_isServiceRunning
                            ? Colors.green.shade100
                            : Colors.red.shade100),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _isServiceRunning
                            ? Icons.shield
                            : Icons.shield_outlined,
                        color: _isServiceRunning ? Colors.green : Colors.red,
                        size: 24,
                      ),
              ),

              const SizedBox(width: 16),

              // Información del estado
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Protección en Segundo Plano',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isLoading
                          ? 'Verificando estado...'
                          : (_isServiceRunning
                                ? 'Activo - Tu dispositivo está protegido'
                                : 'Inactivo - Toca para configurar'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: _isLoading
                            ? Colors.grey
                            : (_isServiceRunning
                                  ? Colors.green.shade700
                                  : Colors.red.shade700),
                      ),
                    ),
                  ],
                ),
              ),

              // Indicador visual
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isLoading
                      ? Colors.grey
                      : (_isServiceRunning ? Colors.green : Colors.red),
                ),
              ),

              const SizedBox(width: 8),

              // Icono de navegación
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
