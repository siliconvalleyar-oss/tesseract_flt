import 'package:flutter/material.dart';

import '../app/routes.dart';
import '../exceptions/permission_exception.dart';
import '../theme/app_theme.dart';
import '../utils/permissions_helper.dart';
import '../widgets/custom_button.dart';

/// Menu principal de la aplicacion. Ofrece acceso a la camara y a la galeria.
class MainMenuView extends StatelessWidget {
  const MainMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: isLandscape
            ? _buildLandscapeLayout(context)
            : _buildPortraitLayout(context),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Padding(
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
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 64),
          _buildButtons(context),
          const Spacer(),
          Text('Version 1.0.0', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildLogo(size: 100),
          const SizedBox(width: 48),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'OCR App',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Extrae texto de imagenes',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                _buildButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo({double size = 120}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      alignment: Alignment.center,
      child: Text(
        'OCR',
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.35,
          fontWeight: FontWeight.bold,
        ),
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
