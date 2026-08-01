import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Controla el modo de tema (claro/oscuro) y el estado del overlay de
/// transicion (radial reveal) al cambiar de tema.
class ThemeController extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.light;

  bool _overlayVisible = false;
  Color _overlayColor = AppColors.lightBackground;
  Offset _overlayOrigin = Offset.zero;

  ThemeMode get mode => _mode;
  bool get overlayVisible => _overlayVisible;
  Color get overlayColor => _overlayColor;
  Offset get overlayOrigin => _overlayOrigin;

  /// Cambia entre claro y oscuro y dispara la transicion radial.
  void toggle(Offset origin) {
    _overlayColor = _mode == ThemeMode.dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    _overlayOrigin = origin;
    _mode = _mode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    _overlayVisible = true;
    notifyListeners();
  }

  /// Oculta el overlay una vez terminada la transicion.
  void hideOverlay() {
    _overlayVisible = false;
    notifyListeners();
  }
}
