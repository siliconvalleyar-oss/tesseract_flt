import 'package:flutter/material.dart';

import '../views/camera_view.dart';
import '../views/gallery_view.dart';
import '../views/main_menu_view.dart';
import '../views/result_view.dart';
import '../views/splash_screen.dart';

/// Definicion centralizada de las rutas de navegacion de la aplicacion.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String mainMenu = '/';
  static const String camera = '/camera';
  static const String gallery = '/gallery';
  static const String result = '/result';

  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    splash: (_) => const SplashScreen(),
    mainMenu: (_) => const MainMenuView(),
    camera: (_) => const CameraView(),
    gallery: (_) => const GalleryView(),
    result: (_) => const ResultView(),
  };
}
