import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _scale = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(_controller);

    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).chain(CurveTween(curve: Curves.easeOut)).animate(_controller);

    _controller.forward();

    // Espera a que termine la animación y navega al Login
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Pequeña pausa opcional
        Timer(const Duration(milliseconds: 250), () {
          if (!mounted) return;
          Navigator.of(context).pushReplacementNamed('/login');
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Colores de tu marca (ajusta a tu gusto)
    const background = Color(0xFFFFFFFF); // blanco
    const brandBlue = Color(0xFF0D4576);

    return Scaffold(
      backgroundColor: background,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Opacity(
              opacity: _opacity.value,
              child: Transform.scale(
                scale: _scale.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo SVG
                    SvgPicture.asset(
                      'lib/assets/logo.svg',
                      width: 160,
                      colorFilter: const ColorFilter.mode(
                        brandBlue,
                        BlendMode.srcIn,
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Texto NEONGUARD
                    Text(
                      'NEONGUARD',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.0,
                        color: brandBlue,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Indicador de carga sutil
                    const SizedBox(
                      width: 34,
                      height: 34,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
