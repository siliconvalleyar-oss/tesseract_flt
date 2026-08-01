import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
import '../controllers/theme_controller.dart';
import '../exceptions/permission_exception.dart';
import '../theme/app_theme.dart';
import '../utils/permissions_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/glassmorphism.dart';
import '../widgets/gradient_background.dart';
import '../widgets/liquid_bar.dart';

/// Menu principal de la aplicacion. Ofrece acceso a la camara y a la galeria.
class MainMenuView extends StatelessWidget {
  const MainMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 32),
                    Text('OCR App', style: Theme.of(context).textTheme.displayLarge),
                    const SizedBox(height: 8),
                    Text(
                      'Extrae texto de imagenes',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 220,
                      child: LiquidBar(
                        progress: 1,
                        height: 6,
                        colors: [AppColors.primary, AppColors.accent],
                      ),
                    ),
                    const SizedBox(height: 48),
                    _buildButtons(context),
                    const Spacer(),
                    Text(
                      'Version 1.0.0',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: _ThemeToggleButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return GlassCard(
      width: 120,
      height: 120,
      borderRadius: 28,
      blur: 10,
      borderWidth: 1,
      padding: const EdgeInsets.all(8),
      gradientColors: [
        AppColors.primary.withValues(alpha: 0.45),
        AppColors.secondary.withValues(alpha: 0.25),
      ],
      borderGradientColors: [
        Colors.white.withValues(alpha: 0.5),
        Colors.white.withValues(alpha: 0.15),
      ],
      child: Center(
        child: Image.asset('assets/icon_launcher.png', fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      children: [
        CustomButton(
          label: 'Camara',
          icon: Icons.camera_alt,
          onPressed: () => _openCamera(context),
        ),
        const SizedBox(height: 16),
        CustomButton(
          label: 'Galeria',
          icon: Icons.photo_library,
          variant: ButtonVariant.secondary,
          onPressed: () => _openGallery(context),
        ),
      ],
    );
  }

  Future<void> _openCamera(BuildContext context) async {
    try {
      await PermissionsHelper.requestCameraPermission();
      if (!context.mounted) return;
      Navigator.pushNamed(context, AppRoutes.camera);
    } on PermissionDeniedException {
      if (!context.mounted) return;
      _showPermissionDialog(
        context,
        'Se necesita acceso a la camara para capturar imagenes.',
      );
    }
  }

  Future<void> _openGallery(BuildContext context) async {
    try {
      await PermissionsHelper.requestGalleryPermission();
      if (!context.mounted) return;
      Navigator.pushNamed(context, AppRoutes.gallery);
    } on PermissionDeniedException {
      if (!context.mounted) return;
      _showPermissionDialog(
        context,
        'Se necesita acceso a la galeria para seleccionar imagenes.',
      );
    }
  }

  void _showPermissionDialog(BuildContext context, String message) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Permiso necesario'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              PermissionsHelper.openAppSettings();
            },
            child: const Text('Abrir ajustes'),
          ),
        ],
      ),
    );
  }
}

/// Boton de vidrio para alternar entre tema claro y oscuro con reveal radial.
class _ThemeToggleButton extends StatefulWidget {
  const _ThemeToggleButton();

  @override
  State<_ThemeToggleButton> createState() => _ThemeToggleButtonState();
}

class _ThemeToggleButtonState extends State<_ThemeToggleButton> {
  Offset? _tapPos;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (details) => _tapPos = details.globalPosition,
      onTap: () => context.read<ThemeController>().toggle(_tapPos ?? Offset.zero),
      child: GlassCard(
        width: 44,
        height: 44,
        borderRadius: 14,
        blur: 6,
        borderWidth: 1,
        padding: const EdgeInsets.all(0),
        child: Center(
          child: Icon(
            Theme.of(context).brightness == Brightness.dark
                ? Icons.light_mode
                : Icons.dark_mode,
            color: AppTheme.textPrimary(context),
            size: 22,
          ),
        ),
      ),
    );
  }
}
