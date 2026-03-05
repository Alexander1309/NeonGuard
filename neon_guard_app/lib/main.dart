import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/about_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/background_settings_screen.dart';
import 'services/notification_service.dart';
import 'services/background_service_simple.dart' as bg;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicializar servicio de notificaciones
    await NotificationService().init();
  } catch (e) {
    debugPrint('Error inicializando servicio de notificaciones: $e');
  }

  // Ejecutar la app
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Inicializar servicios de manera asíncrona después de que la app esté lista
    _initializeBackgroundServices();
  }

  Future<void> _initializeBackgroundServices() async {
    try {
      // Esperar un poco para que la app esté completamente inicializada
      await Future.delayed(const Duration(seconds: 2));

      // Inicializar y comenzar servicio de segundo plano
      await bg.BackgroundService.initializeService();
      await bg.BackgroundService.startService();

      debugPrint('Servicios de segundo plano inicializados correctamente');
    } catch (e) {
      debugPrint('Error inicializando servicios de segundo plano: $e');
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        // App está activa
        debugPrint('App resumed - Verificando estado del servicio');
        _checkBackgroundServiceStatus();
        break;
      case AppLifecycleState.paused:
        // App en segundo plano
        debugPrint('App paused - Asegurando servicio de segundo plano');
        _ensureBackgroundServiceRunning();
        break;
      case AppLifecycleState.detached:
        // App terminada
        debugPrint('App detached');
        break;
      case AppLifecycleState.inactive:
        // App inactiva
        debugPrint('App inactive');
        break;
      case AppLifecycleState.hidden:
        // App oculta
        debugPrint('App hidden');
        break;
    }
  }

  Future<void> _checkBackgroundServiceStatus() async {
    final isRunning = await bg.BackgroundService.isServiceRunning();
    if (!isRunning) {
      await bg.BackgroundService.startService();
    }
  }

  Future<void> _ensureBackgroundServiceRunning() async {
    await bg.BackgroundService.startService();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NeonGuard',
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/menu': (context) => const MenuScreen(),
        '/about': (context) => const AboutScreen(),
        '/perfil': (context) => const ProfileScreen(),
        '/background-settings': (context) => const BackgroundSettingsScreen(),
      },
    );
  }
}
