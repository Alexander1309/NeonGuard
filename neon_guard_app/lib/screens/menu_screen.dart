import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// PDF
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/metrics.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../widgets/metric_card.dart';
import '../widgets/menu_item.dart';
import '../widgets/metrics_chart.dart';
import '../widgets/background_service_status_widget.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const Color brandBlue = Color(0xFF0D4576);

  // ------- Panel flotante -------
  late final AnimationController _panelCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _panelCtrl,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -1.0),
    end: Offset.zero,
  ).animate(_fade);

  bool get _menuOpen => _panelCtrl.value > 0.001;

  void _toggleMenu() {
    if (_menuOpen) {
      _panelCtrl.reverse();
    } else {
      _panelCtrl.forward();
    }
    setState(() {});
  }

  // ------- Estado -------
  final api = ApiService();
  StreamSubscription<Metrics>? _metricsSub;
  int bpm = 0;
  int spo2 = 0;
  double anomalia = 0;
  bool pulseraConectada = false;

  // NUEVOS CAMPOS
  double peso = 0;
  double movimiento = 0;
  double promedio = 0;

  String estadoCalibracion = '🔧 Esperando calibración...';
  bool calibrando = false;

  // Series para la gráfica
  int _tick = 0;
  static const int _maxPuntos = 120;
  final List<FlSpot> _bpmSeries = [];
  final List<FlSpot> _spo2Series = [];
  final List<FlSpot> _anomSeries = [];
  final List<FlSpot> _riesgoSeries = []; // Serie para riesgo
  final List<FlSpot> _movSeries = []; // Serie para movimiento

  // Clave para capturar la gráfica como imagen
  final GlobalKey _chartKey = GlobalKey();

  // Agrega esta variable para el estado del WebSocket
  bool wsConectado = false;

  // Nivel actual de notificación: 0 = none, 1 = alerta (>=40), 2 = riesgo (>=70)
  int _notifLevel = 0;

  // (Solo validación de anomalía permanece en el stream listener.)

  // ...existing code...

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    api.connectWebSocket();

    // Suscripción en tiempo real al stream
    _metricsSub = api.metricsStream.listen((m) {
      if (!mounted) return;
      setState(() {
        bpm = m.bpm;
        spo2 = m.spo2;
        anomalia = m.anomaly.clamp(0, 100).toDouble();
        pulseraConectada = m.connected;
        peso = m.weight;
        movimiento = m.movement;
        promedio = m.promedio;

        _tick++;
        _bpmSeries.add(FlSpot(_tick.toDouble(), bpm.toDouble()));
        _spo2Series.add(FlSpot(_tick.toDouble(), spo2.toDouble()));
        _anomSeries.add(FlSpot(_tick.toDouble(), anomalia));
        _riesgoSeries.add(FlSpot(_tick.toDouble(), m.anomaly));
        _movSeries.add(FlSpot(_tick.toDouble(), movimiento));

        // ...existing code...

        if (_bpmSeries.length > _maxPuntos) _bpmSeries.removeAt(0);
        if (_spo2Series.length > _maxPuntos) _spo2Series.removeAt(0);
        if (_anomSeries.length > _maxPuntos) _anomSeries.removeAt(0);
        if (_riesgoSeries.length > _maxPuntos) _riesgoSeries.removeAt(0);
        if (_movSeries.length > _maxPuntos) _movSeries.removeAt(0);
      });

      // Manejo de notificaciones basado en el valor de `anomalia`.
      // Sólo actuamos si cambia el nivel para evitar recrear timers constantemente.
      final int newLevel = (anomalia >= 70)
          ? 2
          : (anomalia >= 40)
          ? 1
          : 0;

      if (newLevel != _notifLevel) {
        _notifLevel = newLevel;

        if (_notifLevel == 2) {
          // Riesgo alto: repetir cada 2 segundos
          NotificationService().showNotification(
            svgAssetPath: 'lib/assets/icon.png',
            msg:
                'ALERTA: Riesgo, Alto nivel de anomalia: ${anomalia.toStringAsFixed(0)}%',
            repeat: true,
            seconds: 2,
            title: 'NeonGuard',
          );
        } else if (_notifLevel == 1) {
          // Alerta: repetir cada 5 segundos
          NotificationService().showNotification(
            svgAssetPath: 'lib/assets/icon.png',
            msg:
                'Warning: Nivel de Anomalia medio: ${anomalia.toStringAsFixed(0)}%',
            repeat: true,
            seconds: 5,
            title: 'NeonGuard',
          );
        } else {
          NotificationService().cancelRepeat();
        }
      }
      // Solo validación de anomalía (se maneja más abajo mediante _notifLevel)
    });

    // Escucha el estado real del WebSocket
    api.wsConnected.addListener(() {
      if (mounted) {
        setState(() {
          wsConectado = api.wsConnected.value;
        });
      }
    });
    // ...existing code...
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _panelCtrl.dispose();
    _metricsSub?.cancel();
    // ...existing code...
    api.dispose();
    super.dispose();
  }

  // ...existing code...

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      api.connectWebSocket();
      if (wsConectado) {
        NotificationService().showNotification(
          svgAssetPath: 'lib/assets/icon.png',
          msg: 'Conexion Exitosa',
          repeat: false,
          title: 'NeonGuard',
        );
      }
      // api.requestData();
    }
    super.didChangeAppLifecycleState(state);
  }

  Future<void> _calibrar() async {
    if (calibrando) return;
    setState(() {
      calibrando = true;
      estadoCalibracion = '⏳ Calibrando...';
    });
    final ok = await api.calibrate();
    if (!mounted) return;
    setState(() {
      calibrando = false;
      estadoCalibracion = ok
          ? '✅ Calibración completada'
          : '❌ Error en calibración';
      if (wsConectado) {
        NotificationService().showNotification(
          svgAssetPath: 'lib/assets/icon.png',
          msg: 'Calibración Completada',
          repeat: false,
          title: 'NeonGuard',
        );
      }
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(estadoCalibracion)));
  }

  String _nivelTexto(double a) {
    if (a >= 70) return 'Riesgo';
    if (a >= 40) return 'Alerta';
    return 'Normal';
  }

  Color _nivelColor(double a) {
    if (a >= 70) return Colors.redAccent;
    if (a >= 40) return Colors.orange;
    return Colors.green;
  }

  PdfColor _nivelPdfColor(double a) {
    if (a >= 70) return PdfColors.red;
    if (a >= 40) return PdfColors.orange;
    return PdfColors.green;
  }

  // =====================
  // EXPORTACIÓN A **PDF**
  // =====================
  /// Captura el widget de la gráfica como PNG (bytes).
  Future<Uint8List?> _capturarGraficaPNG() async {
    try {
      final context = _chartKey.currentContext;
      if (context == null) return null;
      final boundary = context.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('capturarGrafica error: $e');
      return null;
    }
  }

  /// Genera y comparte el informe PDF con logo, resumen, tabla y gráfica.
  Future<void> _exportarPDF() async {
    try {
      // Logo SVG (opcional)
      String? svgLogo;
      try {
        svgLogo = await rootBundle.loadString('lib/assets/logo.svg');
      } catch (_) {
        svgLogo = null;
      }

      // Capturar la gráfica actual
      final graficaPng = await _capturarGraficaPNG();

      final doc = pw.Document();

      final nivelTexto = _nivelTexto(anomalia);
      final nivelColorPdf = _nivelPdfColor(anomalia);

      // Construir filas para la tabla
      final headers = [
        'Tick',
        'BPM',
        'Oxigenación',
        'Estado',
        'Peso',
        'Movimiento',
        'Promedio',
      ];
      final dataRows = <List<String>>[];
      final int len = _bpmSeries.length;
      final int start = (len - _maxPuntos) < 0 ? 0 : (len - _maxPuntos);
      for (int i = start; i < len; i++) {
        final x = _bpmSeries[i].x.toInt();
        final b = _bpmSeries[i].y.toInt();
        final s = i < _spo2Series.length ? _spo2Series[i].y.toInt() : 0;
        final r = i < _riesgoSeries.length ? _riesgoSeries[i].y : 0.0;
        dataRows.add([
          x.toString(),
          b.toString(),
          '$s',
          r.toStringAsFixed(1),
          peso.toStringAsFixed(1),
          anomalia.toStringAsFixed(1),
          promedio.toStringAsFixed(1),
        ]);
      }

      doc.addPage(
        pw.MultiPage(
          margin: const pw.EdgeInsets.all(24),
          build: (pw.Context ctx) => [
            // Encabezado
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                if (svgLogo != null)
                  pw.Container(
                    height: 40,
                    width: 40,
                    child: pw.SvgImage(svg: svgLogo),
                  ),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Text(
                    'NeonGuard  Informe',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                ),
                pw.Text(
                  _formatDate(DateTime.now()),
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Divider(),

            // Resumen actual
            pw.SizedBox(height: 8),
            pw.Text(
              'Resumen actual',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.Container(
              decoration: pw.BoxDecoration(
                borderRadius: pw.BorderRadius.circular(8),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              padding: const pw.EdgeInsets.all(12),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    children: [
                      pw.Expanded(child: _kv('BPM', bpm.toString())),
                      pw.Expanded(child: _kv('SpO2', '$spo2 %')),
                      pw.Expanded(
                        child: _kv(
                          'Estado',
                          '${anomalia.toStringAsFixed(0)} %',
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 6),
                  pw.Row(
                    children: [
                      pw.Expanded(
                        child: _kv('Peso', '${peso.toStringAsFixed(1)} kg'),
                      ),
                      pw.Expanded(
                        child: _kv(
                          'Movimiento',
                          '${movimiento.toStringAsFixed(1)} %',
                        ),
                      ),
                      pw.Expanded(
                        child: _kv(
                          'Promedio',
                          '${promedio.toStringAsFixed(1)} %',
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 6),
                  pw.Row(
                    children: [
                      pw.Container(
                        width: 10,
                        height: 10,
                        decoration: pw.BoxDecoration(
                          color: nivelColorPdf,
                          shape: pw.BoxShape.circle,
                        ),
                      ),
                      pw.SizedBox(width: 6),
                      pw.Text(
                        'Nivel: $nivelTexto',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          color: nivelColorPdf,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Gráfica capturada
            if (graficaPng != null) ...[
              pw.SizedBox(height: 16),
              pw.Text(
                'Gráfica de tendencias',
                style: pw.TextStyle(
                  fontSize: 14,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Container(
                height: 260,
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(8),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(6),
                  child: pw.Image(
                    pw.MemoryImage(graficaPng),
                    fit: pw.BoxFit.contain,
                  ),
                ),
              ),
            ],

            // Tabla de datos
            pw.SizedBox(height: 16),
            pw.Text(
              'Muestras recientes',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: headers,
              data: dataRows,
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
              ),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerAlignment: pw.Alignment.centerLeft,
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.3),
            ),

            pw.SizedBox(height: 16),
            pw.Text(
              'Nota: Este informe es informativo y no sustituye una valoración médica.',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          ],
        ),
      );

      final dir = (Platform.isAndroid || Platform.isIOS)
          ? await getApplicationDocumentsDirectory()
          : await getTemporaryDirectory();

      final file = File('${dir.path}/informe_neonguard.pdf');
      final bytes = await doc.save();
      await file.writeAsBytes(bytes);

      try {
        await Share.shareXFiles([XFile(file.path)], text: 'Informe NeonGuard');
        NotificationService().showNotification(
          svgAssetPath: 'lib/assets/icon.png',
          msg: 'Informe Generado Con Exito',
          repeat: false,
          title: 'NeonGuard',
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF guardado en: ${file.path}')),
        );
      }
    } catch (e) {
      debugPrint('PDF export error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo generar el PDF: $e')));
    }
  }

  String _formatDate(DateTime dt) {
    two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)} ${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }

  pw.Widget _kv(String k, String v) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            k,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 2),
          pw.Text(v, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nivel = _nivelTexto(anomalia);
    final nivelColor = _nivelColor(anomalia);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'lib/assets/logo.svg',
              width: 36,
              height: 36,
              colorFilter: const ColorFilter.mode(
                Color(0xFF0D4576),
                BlendMode.srcIn,
              ),
              placeholderBuilder: (ctx) => const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            const Text(
              'NeonGuard',
              style: TextStyle(
                color: brandBlue,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Más',
            icon: const Icon(Icons.more_vert, color: brandBlue),
            onPressed: _toggleMenu,
          ),
        ],
      ),
      body: Stack(
        children: [
          // --------- Contenido principal ----------
          Positioned.fill(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Widget de estado del servicio de segundo plano
                  const BackgroundServiceStatusWidget(),

                  const SizedBox(height: 16),

                  // Iconos de pulsera y servidor alineados a la derecha con espaciado
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Pulsera
                      const Icon(Icons.watch, color: Colors.black54, size: 28),
                      const SizedBox(width: 6),
                      pulseraConectada
                          ? const Icon(
                              Icons.signal_cellular_alt,
                              color: Colors.green,
                              size: 22,
                            )
                          : const Icon(
                              Icons.signal_cellular_off,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                      const SizedBox(width: 10),
                      // Servidor (WebSocket)
                      const Icon(Icons.dns, color: Colors.black54, size: 28),
                      const SizedBox(width: 6),
                      wsConectado
                          ? const Icon(
                              Icons.signal_cellular_alt,
                              color: Colors.green,
                              size: 22,
                            )
                          : const Icon(
                              Icons.signal_cellular_off,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                      const SizedBox(width: 6),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Columna izquierda con 4 cards
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: MetricCard(
                                    emoji: '❤️',
                                    label: 'BPM',
                                    value: '$bpm',
                                    color: Colors.redAccent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: MetricCard(
                                    emoji: '🩸',
                                    label: 'Saturación',
                                    value: '$spo2%',
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: MetricCard(
                                    emoji: '⚖️',
                                    label: 'Peso',
                                    value: '${peso.toStringAsFixed(1)} kg',
                                    color: Colors.teal,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: MetricCard(
                                    emoji: '📈',
                                    label: 'Promedio',
                                    value: '${promedio.toStringAsFixed(1)} %',
                                    color: Colors.orange,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Card de riesgo a la derecha, ocupando el alto de dos cards
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 180,
                          child: MetricCard(
                            emoji: '⚠️',
                            label: 'Estado',
                            alignment: CrossAxisAlignment.center,
                            padding: const EdgeInsets.only(
                              left: 12,
                              right: 12,
                              bottom: 12,
                              top: 45,
                            ),
                            value: '${anomalia.toStringAsFixed(0)}%',
                            color: nivelColor,
                            extra: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: nivelColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    nivel,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: nivelColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                ElevatedButton.icon(
                                  onPressed: calibrando ? null : _calibrar,
                                  icon: const Icon(Icons.build),
                                  label: Text(
                                    calibrando
                                        ? 'Calibrando…'
                                        : 'Calibrar Sensores',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: brandBlue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const SizedBox.shrink(),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              estadoCalibracion,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Envolver la gráfica para poder capturarla
                  RepaintBoundary(
                    key: _chartKey,
                    child: MetricsChart(
                      bpmSeries: _bpmSeries,
                      spo2Series: _spo2Series,
                      riesgoSeries: _riesgoSeries,
                      movSeries: _movSeries,
                      tick: _tick,
                      maxPoints: _maxPuntos,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón de exportación (ahora después de la gráfica)
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _exportarPDF,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandBlue,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text('📄 Exportar informe PDF'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // --------- Scrim ----------
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _panelCtrl,
              builder: (context, child) =>
                  IgnorePointer(ignoring: !_menuOpen, child: child),
              child: GestureDetector(
                onTap: _toggleMenu,
                child: FadeTransition(
                  opacity: _fade,
                  child: Container(color: Colors.black.withOpacity(0.08)),
                ),
              ),
            ),
          ),

          // --------- Panel superior flotante ----------
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: AnimatedBuilder(
              animation: _panelCtrl,
              builder: (context, child) =>
                  IgnorePointer(ignoring: !_menuOpen, child: child!),
              child: SlideTransition(
                position: _slide,
                child: FadeTransition(
                  opacity: _fade,
                  child: Material(
                    elevation: 2,
                    color: Colors.white,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TopMenuItem(
                          icon: Icons.person,
                          text: 'Perfil',
                          onTap: () {
                            _toggleMenu();
                            Navigator.pushNamed(context, '/perfil');
                          },
                        ),
                        const Divider(height: 1),
                        TopMenuItem(
                          icon: Icons.info_outline,
                          text: 'Acerca de',
                          onTap: () {
                            _toggleMenu();
                            Navigator.pushNamed(context, '/about');
                          },
                        ),
                        const Divider(height: 1),
                        TopMenuItem(
                          icon: Icons.settings_backup_restore,
                          text: 'Segundo Plano',
                          onTap: () {
                            _toggleMenu();
                            Navigator.pushNamed(
                              context,
                              '/background-settings',
                            );
                          },
                        ),
                        const Divider(height: 1),
                        TopMenuItem(
                          icon: Icons.logout,
                          text: 'Cerrar sesión',
                          textColor: Colors.redAccent,
                          iconColor: Colors.redAccent,
                          onTap: () {
                            _toggleMenu();
                            Navigator.pushReplacementNamed(context, '/login');
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
