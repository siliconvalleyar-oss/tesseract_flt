import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/ocr_controller.dart';
import '../exceptions/ocr_exception.dart';
import '../exceptions/permission_exception.dart';
import '../models/ocr_result.dart';
import '../theme/app_theme.dart';
import '../utils/permissions_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/glassmorphism.dart';
import '../widgets/gradient_background.dart';
import '../widgets/liquid_bar.dart';
import '../widgets/loading_indicator.dart';

/// Vista de resultado del OCR: muestra el texto extraido y permite
/// copiarlo, compartirlo o guardarlo en un archivo local.
class ResultView extends StatelessWidget {
  const ResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resultado OCR')),
      body: GradientBackground(
        child: SafeArea(
          child: Consumer<OcrController>(
            builder: (context, controller, child) {
              if (controller.isProcessing) {
                return const _ProcessingState();
              }
              if (controller.errorMessage != null) {
                return _ErrorState(
                  message: controller.errorMessage!,
                  onRetry: () => _retry(context, controller),
                  onNewImage: () => _goToMainMenu(context),
                );
              }
              final result = controller.lastResult;
              if (result == null) {
                return const _EmptyState();
              }
              return _ResultContent(result: result);
            },
          ),
        ),
      ),
    );
  }

  Future<void> _retry(BuildContext context, OcrController controller) async {
    final String? path = controller.lastImagePath;
    if (path == null) {
      _goToMainMenu(context);
      return;
    }
    controller.clearError();
    final bool success = await controller.processImage(path);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.errorMessage ?? 'Error al procesar.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _goToMainMenu(BuildContext context) {
    context.read<OcrController>().clearResult();
    Navigator.popUntil(context, (route) => route.isFirst);
  }
}

class _ResultContent extends StatelessWidget {
  final OcrResult result;

  const _ResultContent({required this.result});

  @override
  Widget build(BuildContext context) {
    final String text = result.text;
    final double confidence = result.confidence;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildConfidenceIndicator(context, confidence),
          const SizedBox(height: 16),
          Expanded(
            child: GlassCard(
              width: double.infinity,
              borderRadius: 16,
              blur: 12,
              borderWidth: 1,
              padding: const EdgeInsets.all(16),
              child: text.isEmpty
                  ? Center(
                      child: Text(
                        'No se detecto texto en la imagen.',
                        style: TextStyle(color: AppTheme.textSecondary(context)),
                      ),
                    )
                  : SelectableText(
                      text,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildActionButton(
                context,
                icon: Icons.copy,
                tooltip: 'Copiar',
                onPressed: () => _copyText(context, text),
              ),
              _buildActionButton(
                context,
                icon: Icons.share,
                tooltip: 'Compartir',
                onPressed: () => _shareText(context, text),
              ),
              _buildActionButton(
                context,
                icon: Icons.save,
                tooltip: 'Guardar',
                onPressed: () => _saveTextToFile(context, text),
              ),
            ],
          ),
          const SizedBox(height: 16),
          CustomButton(
            label: 'Nueva imagen',
            icon: Icons.camera_alt,
            onPressed: () {
              context.read<OcrController>().clearResult();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildConfidenceIndicator(BuildContext context, double confidence) {
    final int percentage = (confidence * 100).round().clamp(0, 100);
    final bool high = confidence >= 0.6;
    return GlassCard(
      width: double.infinity,
      borderRadius: 16,
      blur: 10,
      borderWidth: 1,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Confianza', style: Theme.of(context).textTheme.titleMedium),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: high ? AppColors.success : AppColors.warning,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LiquidBar(
            progress: confidence.clamp(0.0, 1.0),
            height: 6,
            colors: high
                ? const [AppColors.primary, AppColors.accent]
                : const [AppColors.warning, AppColors.secondary],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      child: GlassCard(
        width: 56,
        height: 56,
        borderRadius: 16,
        blur: 8,
        borderWidth: 1,
        padding: const EdgeInsets.all(0),
        gradientColors: [
          AppColors.primary.withValues(alpha: 0.28),
          AppColors.secondary.withValues(alpha: 0.12),
        ],
        child: InkWell(
          onTap: onPressed,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Icon(icon, size: 24, color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  Future<void> _copyText(BuildContext context, String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Texto copiado al portapapeles'),
          backgroundColor: AppColors.success,
        ),
      );
    } on PlatformException {
      if (!context.mounted) return;
      _showErrorSnack(context, 'No se pudo copiar el texto.');
    }
  }

  Future<void> _shareText(BuildContext context, String text) async {
    try {
      await Share.share(text, subject: 'Texto extraido con OCR App');
    } catch (e) {
      if (!context.mounted) return;
      _showErrorSnack(context, 'No se pudo compartir el texto.');
    }
  }

  Future<void> _saveTextToFile(BuildContext context, String text) async {
    if (!await _requestStorage(context)) return;

    try {
      final String documentsPath = '/sdcard/Documents/tesseract';
      final File file = await _writeFile(documentsPath, text);
      if (!context.mounted) return;
      _showSuccessSnack(context, 'Guardado en: ${file.path}');
    } on StorageException catch (e) {
      // Si la ruta directa falla (scoped storage), se usa la carpeta
      // privada de documentos de la aplicacion.
      try {
        final Directory docsDir = await getApplicationDocumentsDirectory();
        final File file = await _writeFile(docsDir.path, text);
        if (!context.mounted) return;
        _showSuccessSnack(
          context,
          'Guardado en: ${file.path}\n(acceso completo desactivado)',
        );
      } catch (e2) {
        if (!context.mounted) return;
        _showErrorSnack(context, e.message);
      }
    }
  }

  Future<bool> _requestStorage(BuildContext context) async {
    try {
      await PermissionsHelper.requestStoragePermission();
      return true;
    } on PermissionDeniedException {
      if (!context.mounted) return false;
      await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Acceso al almacenamiento'),
          content: const Text(
            'Para guardar en la carpeta Documents se necesita el acceso '
            'a todos los archivos. Puedes abrir los ajustes y activarlo, '
            'o cancelar para guardar en la carpeta interna de la app.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Guardar interno'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
                PermissionsHelper.openAppSettings();
              },
              child: const Text('Abrir ajustes'),
            ),
          ],
        ),
      );
      // El guardado interno se realiza en el flujo normal.
      return true;
    }
  }

  Future<File> _writeFile(String directoryPath, String text) async {
    final Directory directory = Directory(directoryPath);
    try {
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      final DateTime now = DateTime.now();
      final String fileName =
          'tesseract(${_two(now.year)}${_two(now.month)}${_two(now.day)}_${_two(now.hour)}${_two(now.minute)}).txt';
      final File file = File('${directory.path}/$fileName');
      await file.writeAsString(text);
      return file;
    } catch (e) {
      throw StorageException('No se pudo guardar el archivo: $e');
    }
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  void _showErrorSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showSuccessSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.success,
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

class _ProcessingState extends StatelessWidget {
  const _ProcessingState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const LoadingIndicator(),
          const SizedBox(height: 16),
          const Text('Procesando imagen con OCR...'),
          const SizedBox(height: 8),
          Text(
            'Extraccion 100% local',
            style: TextStyle(color: AppTheme.textSecondary(context)),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onNewImage;

  const _ErrorState({
    required this.message,
    required this.onRetry,
    required this.onNewImage,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Reintentar',
              icon: Icons.refresh,
              onPressed: onRetry,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onNewImage,
              child: const Text('Nueva imagen'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.text_fields, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text('Aun no hay texto extraido'),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Inicio',
            icon: Icons.home,
            onPressed: () {
              context.read<OcrController>().clearResult();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
