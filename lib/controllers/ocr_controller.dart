import 'package:flutter/foundation.dart';

import '../services/ocr_service.dart';
import '../models/ocr_result.dart';
import '../exceptions/ocr_exception.dart';

/// Controlador de logica OCR con gestion de estado (MVVM).
class OcrController extends ChangeNotifier {
  final OcrService _ocrService;

  bool _isProcessing = false;
  String? _errorMessage;
  OcrResult? _lastResult;
  String? _lastImagePath;

  OcrController(this._ocrService);

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  OcrResult? get lastResult => _lastResult;
  String? get lastImagePath => _lastImagePath;

  /// Procesa la imagen ubicada en [imagePath] y actualiza el estado.
  Future<bool> processImage(String imagePath) async {
    _isProcessing = true;
    _errorMessage = null;
    _lastResult = null;
    _lastImagePath = imagePath;
    notifyListeners();

    try {
      final OcrResult result = await _ocrService.extractText(imagePath);
      _lastResult = result;
      return true;
    } on OcrException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  /// Limpia el mensaje de error actual.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Limpia el resultado actual.
  void clearResult() {
    _lastResult = null;
    _lastImagePath = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}
