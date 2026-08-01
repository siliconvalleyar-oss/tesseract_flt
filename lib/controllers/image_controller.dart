import 'dart:io';

import 'package:flutter/foundation.dart';

import '../utils/image_processor.dart';

/// Controlador de gestion de imagenes: ruta seleccionada y preprocesamiento.
class ImageController extends ChangeNotifier {
  String? _lastImagePath;
  bool _isOptimizing = false;

  String? get lastImagePath => _lastImagePath;
  bool get isOptimizing => _isOptimizing;

  /// Almacena la ruta de la imagen seleccionada/capturada.
  void setImagePath(String path) {
    _lastImagePath = path;
    notifyListeners();
  }

  /// Optimiza la imagen para mejorar el rendimiento del OCR.
  Future<File> prepareImage(File imageFile) async {
    _isOptimizing = true;
    notifyListeners();
    try {
      final File optimized = await ImageProcessor.optimize(imageFile);
      _lastImagePath = optimized.path;
      return optimized;
    } finally {
      _isOptimizing = false;
      notifyListeners();
    }
  }
}
