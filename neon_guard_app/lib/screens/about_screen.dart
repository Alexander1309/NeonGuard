import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pantalla "Acerca de" con estilo NeonGuard.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color brandBlue = Color(0xFF0D4576);
  static const Color bg = Color(0xFFF5F6F7);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        title: const Text(
          'Acerca de',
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
                _SectionCard(
                  title: '🧠 NeonGuard',
                  children: const [
                    Text(
                      'NeonGuard es un sistema inteligente de monitoreo del sueño infantil que '
                      'combina sensores de presión (FSR) y una pulsera biométrica para detectar '
                      'signos vitales y anomalías durante el sueño. El sistema opera en tiempo real '
                      'y cuenta con una app móvil para visualizar la información y exportar reportes.',
                      style: TextStyle(height: 1.35),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Instituto Tecnológico Superior de Monclova',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: 'ℹ️ Información de la app',
                  children: [
                    const _InfoRow(label: 'Nombre', value: 'NeonGuard'),
                    _InfoRow(label: 'Versión', value: version),
                    _InfoRow(label: 'Build', value: build),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: '👤 Creadores de NeonGuard',
                  children: const [
                    _Subtitle('👨‍💻 Programador'),
                    _LinkText('Alexander Uriel Torres Pérez'),
                    SizedBox(height: 10),
                    _Subtitle('🎨 Diseñador y modelador'),
                    _LinkText('Luis Ángel Córdova Ceniceros'),
                    SizedBox(height: 10),
                    _Subtitle('🔌 Eléctrico'),
                    _LinkText('Pablo Emiliano Sánchez Campos'),
                    SizedBox(height: 10),
                    _Subtitle('🏢 Administración'),
                    _LinkText('Agari Desirée Galván Rangel'),
                    _LinkText('Jessica Larissa Ochoa Díaz'),
                  ],
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  title: '📜 Créditos y contacto',
                  children: const [
                    _Bullet('Interfaz móvil y reportes PDF.'),
                    _Bullet(
                      'Integración con sensores FSR y pulsera biométrica.',
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.email_outlined,
                          size: 18,
                          color: AboutScreen.brandBlue,
                        ),
                        SizedBox(width: 8),
                        _LinkText(
                          'Contacto del equipo',
                          url: 'mailto:equipo@neonguard.app',
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/* -------------------- Widgets de estilo -------------------- */

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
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
            style: const TextStyle(
              color: AboutScreen.brandBlue,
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

class _Subtitle extends StatelessWidget {
  const _Subtitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 110,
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
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.circle, size: 6, color: AboutScreen.brandBlue),
        const SizedBox(width: 10),
        Expanded(child: Text(text)),
      ],
    );
  }
}

/// Texto con estilo de enlace. Si `url` es null, solo muestra el texto.
/// Acepta tanto `http...` como `mailto:...`.
class _LinkText extends StatelessWidget {
  const _LinkText(this.label, {this.url});
  final String label;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      color: Colors.blue.shade700,
      decoration: TextDecoration.underline,
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 6),
      child: GestureDetector(
        onTap: () => _open(context),
        child: Text(label, style: style),
      ),
    );
  }

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(
      context,
    ); // capturado antes del await
    if (url == null || url!.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Enlace no disponible')),
      );
      return;
    }

    final uri = Uri.parse(url!);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!context.mounted) return; // seguro tras el await

    if (!ok) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace')),
      );
    }
  }
}
