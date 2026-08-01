import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../app/routes.dart';
import '../controllers/image_controller.dart';
import '../controllers/ocr_controller.dart';
import '../exceptions/permission_exception.dart';
import '../theme/app_theme.dart';
import '../utils/permissions_helper.dart';
import '../widgets/custom_button.dart';
import '../widgets/gradient_background.dart';
import '../widgets/loading_indicator.dart';

/// Vista de seleccion de imagen desde la galeria del dispositivo.
class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  final ImagePicker _picker = ImagePicker();

  String? _imagePath;
  bool _isPicking = false;
  bool _isProcessing = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _pickImage());
  }

  Future<void> _pickImage() async {
    setState(() {
      _isPicking = true;
      _errorMessage = null;
    });
    try {
      await PermissionsHelper.requestGalleryPermission();
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 85,
      );
      if (!mounted) return;
      setState(() {
        _isPicking = false;
        _imagePath = image?.path;
      });
      if (image != null) {
        context.read<ImageController>().setImagePath(image.path);
      }
    } on PermissionDeniedException {
      if (!mounted) return;
      setState(() {
        _isPicking = false;
        _errorMessage =
            'Se necesita acceso a la galeria para seleccionar imagenes.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isPicking = false;
        _errorMessage = 'Error al abrir la galeria: $e';
      });
    }
  }

  Future<void> _processOcr() async {
    if (_imagePath == null) return;
    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });
    try {
      final OcrController ocrController = context.read<OcrController>();
      final bool success = await ocrController.processImage(_imagePath!);
      if (!mounted) return;
      if (success) {
        Navigator.pushReplacementNamed(context, AppRoutes.result);
      } else {
        setState(() {
          _errorMessage =
              ocrController.errorMessage ?? 'Error al procesar la imagen.';
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Error al procesar la imagen: $e';
        _isProcessing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeria'),
        automaticallyImplyLeading: true,
      ),
      body: GradientBackground(child: SafeArea(child: _buildBody(context))),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isPicking) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingIndicator(),
            SizedBox(height: 16),
            Text('Seleccionando imagen...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildError();
    }

    if (_imagePath == null) {
      return _buildEmptyState();
    }

    return _buildPreview();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.photo_library, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text('No se selecciono ninguna imagen'),
          const SizedBox(height: 24),
          CustomButton(
            label: 'Seleccionar imagen',
            icon: Icons.photo_library,
            onPressed: _pickImage,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Volver al menu'),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_imagePath!),
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    const Center(child: Text('No se pudo mostrar la imagen')),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_isProcessing)
            const LoadingIndicator()
          else
            Column(
              children: [
                CustomButton(
                  label: 'Extraer texto',
                  icon: Icons.text_fields,
                  onPressed: _processOcr,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Otra imagen'),
                    ),
                    const SizedBox(width: 16),
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('Cancelar'),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_errorMessage!, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Reintentar',
              icon: Icons.refresh,
              onPressed: _pickImage,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Volver al menu'),
            ),
          ],
        ),
      ),
    );
  }
}
