import 'dart:async';
import 'dart:io';

import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

import '../exceptions/ocr_exception.dart';
import '../models/ocr_result.dart';
import '../utils/image_processor.dart';

/// Servicio para extraer texto de imagenes usando OCR.
abstract class OcrService {
  /// Inicializa el motor OCR y carga los datos de idioma necesarios.
  Future<void> initialize();

  /// Extrae texto de la imagen ubicada en [imagePath].
  Future<OcrResult> extractText(String imagePath);

  /// Libera los recursos utilizados por el servicio OCR.
  Future<void> dispose();
}

/// Implementacion concreta basada en el motor Tesseract a traves del
/// plugin `flutter_tesseract_ocr`.
class TesseractOcrService implements OcrService {
  static const String _language = 'spa+eng';
  static const int _timeoutSeconds = 30;
  static const Map<String, String> _args = <String, String>{'psm': '3'};

  bool _isInitialized = false;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      await FlutterTesseractOcr.getTessdataPath();
      _isInitialized = true;
    } catch (e) {
      throw OcrInitializationException(
        'No se pudo inicializar el motor OCR: $e',
      );
    }
  }

  @override
  Future<OcrResult> extractText(String imagePath) async {
    final File file = File(imagePath);
    if (!await file.exists()) {
      throw FileNotFoundException(imagePath);
    }

    try {
      final File optimized = await ImageProcessor.optimize(file);
      final String text = await FlutterTesseractOcr.extractText(
        optimized.path,
        language: _language,
        args: _args,
      ).timeout(const Duration(seconds: _timeoutSeconds));

      return OcrResult(
        text: text.trim(),
        confidence: _estimateConfidence(text),
        language: _language,
        timestamp: DateTime.now(),
      );
    } on OcrException {
      rethrow;
    } on TimeoutException {
      throw const OcrProcessingException(
        'El procesamiento OCR excedio el tiempo limite.',
      );
    } catch (e) {
      throw OcrProcessingException('Error al procesar la imagen: $e');
    }
  }

  /// Estima un nivel de confianza (0.0 a 1.0) a partir del texto extraido.
  /// El plugin Tesseract no expone metadatos de confianza, por lo que se usa
  /// una heuristica basada en la longitud del texto reconocido.
  double _estimateConfidence(String text) {
    if (text.trim().isEmpty) return 0.0;
    final int length = text.trim().length;
    if (length < 3) return 0.2;
    if (length < 10) return 0.5;
    if (length < 50) return 0.8;
    return 0.95;
  }

  @override
  Future<void> dispose() async {
    _isInitialized = false;
  }
}
