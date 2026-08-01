import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Fondo con gradiente de la aplicacion (seguro para light/dark).
/// Se coloca como contenedor raiz de cada vista.
class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: AppTheme.backgroundGradient(Theme.of(context).brightness),
      ),
      child: child,
    );
  }
}
