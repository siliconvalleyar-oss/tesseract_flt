import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_background.dart';

/// Pantalla de inicio animada. Muestra el icono del launcher (SVG) que se
/// agranda y achica desde el centro durante 4 segundos (adelante, atras,
/// vuelve adelante) mientras desciende durante los primeros 3 segundos,
/// y navega al menu principal al terminar.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.2, curve: Curves.easeIn),
      ),
    );

    _pulseScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.5).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.5, end: 0.7).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.7, end: 1.0).chain(
          CurveTween(curve: Curves.easeInOut),
        ),
        weight: 30,
      ),
    ]).animate(_controller);

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 4000), () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, AppRoutes.mainMenu);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final double t = _controller.value;
              final double downT = (t / 0.75).clamp(0.0, 1.0);
              final double dy = 90 * Curves.easeOutCubic.transform(downT);
              return Transform.translate(
                offset: Offset(0.0, dy),
                child: Transform.scale(
                  alignment: Alignment.center,
                  scale: _pulseScale.value,
                  child: child,
                ),
              );
            },
            child: FadeTransition(
              opacity: _fadeIn,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/icon_launcher.png',
                    width: 200,
                    height: 200,
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'OCR App',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary(context),
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Extrae texto de imagenes',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

