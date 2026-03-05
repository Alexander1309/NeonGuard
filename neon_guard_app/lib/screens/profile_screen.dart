// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color brandBlue = Color(0xFF0D4576);
  static const Color bg = Color(0xFFF5F6F7);

  // ---- Datos simulados ----
  String nombre = 'Alexander Uriel Torres Pérez';
  String correo = 'alexander@neonguard.app';
  String rol = 'Programador';
  String institucion = 'Instituto Tecnológico Superior de Monclova';

  bool notif = true;
  bool modoOscuro = false;
  bool pulseraConectada = true;

  // WebSocket
  final ApiService api = ApiService();
  bool wsConectado = false;
  final TextEditingController _wsController = TextEditingController();

  String get _iniciales {
    final parts = nombre.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'NG';
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1 && parts.last.isNotEmpty ? parts.last[0] : '';
    final txt = (first + last).toUpperCase();
    return txt.isEmpty ? 'NG' : txt;
  }

  @override
  void initState() {
    super.initState();
    _initWsSettings();
  }

  Future<void> _initWsSettings() async {
    await api.loadWsUrl();
    _wsController.text = api.wsUrl;
    _checkWebSocket();
  }

  void _checkWebSocket() {
    try {
      api.connectWebSocket();
      setState(() {
        wsConectado = true;
      });
    } catch (_) {
      setState(() {
        wsConectado = false;
      });
    }
  }

  void _reconnectWebSocket() async {
    setState(() {
      wsConectado = false;
    });
    api.disconnectWebSocket();
    await Future.delayed(const Duration(milliseconds: 500));
    try {
      api.connectWebSocket();
      setState(() {
        wsConectado = true;
      });
      _simuSnack('Reconexión exitosa');
    } catch (_) {
      setState(() {
        wsConectado = false;
      });
      _simuSnack('No se pudo reconectar');
    }
  }

  Future<void> _saveWsUrlAndReconnect() async {
    final url = _wsController.text.trim();
    if (url.isEmpty) {
      _simuSnack('Ingrese la URL del WebSocket');
      return;
    }
    await api.saveWsUrl(url);
    _simuSnack('URL guardada');
    // reconectar usando la nueva URL
    _reconnectWebSocket();
  }

  @override
  Widget build(BuildContext context) {
    final theme = modoOscuro ? ThemeData.dark() : ThemeData.light();
    final colorBg = modoOscuro ? Colors.grey[900]! : bg;
    final colorCard = modoOscuro ? Colors.grey[850]! : Colors.white;
    final colorText = modoOscuro ? Colors.white : Colors.black87;

    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: colorBg,
        appBar: AppBar(
          backgroundColor: colorCard,
          elevation: 0.5,
          title: const Text(
            'Perfil',
            style: TextStyle(color: brandBlue, fontWeight: FontWeight.w700),
          ),
          iconTheme: const IconThemeData(color: brandBlue),
        ),
        body: FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snap) {
            final version = snap.data?.version ?? '—';
            final build = snap.data?.buildNumber ?? '—';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ---- Header perfil ----
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: _cardDecor(colorCard),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: brandBlue.withOpacity(.12),
                          child: Text(
                            _iniciales,
                            style: const TextStyle(
                              color: brandBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nombre,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                  color: colorText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                correo,
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Editar (simulado)',
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: brandBlue,
                          ),
                          onPressed: () =>
                              _simuSnack('Edición de perfil simulada'),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ---- Información ----
                  _SectionCard(
                    title: '👤 Información',
                    color: colorCard,
                    textColor: colorText,
                    children: [
                      _InfoRow(label: 'Rol', value: rol, textColor: colorText),
                      _InfoRow(
                        label: 'Institución',
                        value: institucion,
                        textColor: colorText,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ---- Preferencias (simuladas) ----
                  _SectionCard(
                    title: '⚙️ Preferencias',
                    color: colorCard,
                    textColor: colorText,
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Notificaciones',
                          style: TextStyle(color: colorText),
                        ),
                        value: notif,
                        onChanged: (v) {
                          setState(() => notif = v);
                          _simuSnack(
                            'Notificaciones ${v ? 'activadas' : 'desactivadas'}',
                          );
                        },
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Modo oscuro',
                          style: TextStyle(color: colorText),
                        ),
                        value: modoOscuro,
                        onChanged: (v) {
                          setState(() => modoOscuro = v);
                          _simuSnack(
                            'Modo oscuro ${v ? 'activado' : 'desactivado'}',
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ---- Dispositivo ----
                  _SectionCard(
                    title: '⌚ Dispositivo',
                    color: colorCard,
                    textColor: colorText,
                    children: [
                      // Campo para cambiar la IP/URL del WebSocket
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _wsController,
                                decoration: InputDecoration(
                                  labelText: 'WebSocket URL',
                                  hintText: 'ws://192.168.0.50:81',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _saveWsUrlAndReconnect,
                              child: const Text('Guardar'),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: (pulseraConectada ? Colors.green : Colors.red)
                              .withOpacity(.08),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: pulseraConectada
                                ? Colors.green
                                : Colors.redAccent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              pulseraConectada
                                  ? Icons.check_circle
                                  : Icons.error,
                              color: pulseraConectada
                                  ? Colors.green
                                  : Colors.redAccent,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                pulseraConectada
                                    ? 'Pulsera conectada — NG-001'
                                    : 'Pulsera desconectada',
                                style: TextStyle(
                                  color: pulseraConectada
                                      ? Colors.green.shade800
                                      : Colors.red.shade800,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                setState(
                                  () => pulseraConectada = !pulseraConectada,
                                );
                                _simuSnack(
                                  pulseraConectada
                                      ? 'Pulsera conectada'
                                      : 'Pulsera desconectada',
                                );
                              },
                              child: Text(
                                pulseraConectada ? 'Desvincular' : 'Vincular',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Estado de conexión y botón de reconexión
                      Row(
                        children: [
                          Icon(
                            wsConectado ? Icons.check_circle : Icons.error,
                            color: wsConectado
                                ? Colors.green
                                : Colors.redAccent,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              wsConectado
                                  ? 'Módulo NeonGuard conectado'
                                  : 'Módulo NeonGuard desconectado',
                              style: TextStyle(
                                color: wsConectado
                                    ? Colors.green.shade800
                                    : Colors.red.shade800,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _reconnectWebSocket,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reconectar'),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ---- Seguridad ----
                  _SectionCard(
                    title: '🔒 Seguridad',
                    color: colorCard,
                    textColor: colorText,
                    children: [
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.lock_outline,
                          color: brandBlue,
                        ),
                        title: Text(
                          'Cambiar contraseña',
                          style: TextStyle(color: colorText),
                        ),
                        subtitle: const Text('Función simulada'),
                        onTap: () =>
                            _simuSnack('Cambio de contraseña simulado'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // ---- App ----
                  _SectionCard(
                    title: '📱 Aplicación',
                    color: colorCard,
                    textColor: colorText,
                    children: [
                      _InfoRow(
                        label: 'Versión',
                        value: version,
                        textColor: colorText,
                      ),
                      _InfoRow(
                        label: 'Build',
                        value: build,
                        textColor: colorText,
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/about'),
                          icon: const Icon(
                            Icons.info_outline,
                            color: brandBlue,
                          ),
                          label: const Text('Acerca de NeonGuard'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ---- Cerrar sesión ----
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/login',
                        (_) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.logout),
                    label: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _simuSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _wsController.dispose();
    super.dispose();
  }

  BoxDecoration _cardDecor(Color color) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          blurRadius: 8,
          offset: Offset(0, 2),
          color: Color(0x1A000000),
        ),
      ],
    );
  }
}

/* -------------------- Widgets compartidos (estilo) -------------------- */

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.children,
    this.color,
    this.textColor,
  });

  final String title;
  final List<Widget> children;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            offset: Offset(0, 2),
            color: Color(0x1A000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: textColor ?? _SectionCardStyle.brandBlue,
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: .2,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _SectionCardStyle {
  static const brandBlue = Color(0xFF0D4576);
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.textColor});
  final String label;
  final String value;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontWeight: FontWeight.w700, color: textColor),
            ),
          ),
        ],
      ),
    );
  }
}
