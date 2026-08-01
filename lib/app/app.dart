import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/theme_transition_overlay.dart';
import 'routes.dart';

/// Widget raiz de la aplicacion.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeController>(
      builder: (context, themeController, _) {
        return MaterialApp(
          title: 'OCR App',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeController.mode,
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.splash,
          builder: (context, child) {
            return Stack(
              children: [
                ?child,
                if (themeController.overlayVisible)
                  ThemeTransitionOverlay(
                    backgroundColor: themeController.overlayColor,
                    origin: themeController.overlayOrigin,
                    onComplete: themeController.hideOverlay,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
