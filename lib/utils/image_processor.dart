import 'dart:io';

import 'package:image/image.dart' as img;

import '../exceptions/image_exception.dart';

/// Utilidad para preprocesamiento de imagenes antes del reconocimiento OCR.
///
/// Todas las operaciones son estaticas y devuelven el archivo modificado.
class ImageProcessor {
  ImageProcessor._();

  static const int _defaultMaxWidth = 1024;
  static const int _jpgQuality = 85;

  /// Redimensiona la imagen a [maxWidth] px y la re-comprime en JPEG.
  static Future<File> optimize(
    File imageFile, {
    int maxWidth = _defaultMaxWidth,
  }) async {
    try {
      final img.Image? decoded = img.decodeImage(await imageFile.readAsBytes());
      if (decoded == null) {
        throw const InvalidImageFormatException('desconocido');
      }
      final img.Image resized = img.copyResize(decoded, width: maxWidth);
      final List<int> bytes = img.encodeJpg(resized, quality: _jpgQuality);
      return File(imageFile.path).writeAsBytes(bytes);
    } on InvalidImageFormatException {
      rethrow;
    } catch (e) {
      throw ImageProcessingException('No se pudo optimizar la imagen: $e');
    }
  }

  /// Rota la imagen la cantidad de grados indicada (90, 180, 270).
  static Future<File> rotate(File imageFile, int degrees) async {
    try {
      final img.Image? decoded = img.decodeImage(await imageFile.readAsBytes());
      if (decoded == null) {
        throw const InvalidImageFormatException('desconocido');
      }
      final img.Image rotated = img.copyRotate(decoded, angle: degrees);
      final List<int> bytes = img.encodeJpg(rotated, quality: _jpgQuality);
      return File(imageFile.path).writeAsBytes(bytes);
    } on InvalidImageFormatException {
      rethrow;
    } catch (e) {
      throw ImageProcessingException('No se pudo rotar la imagen: $e');
    }
  }

  /// Convierte la imagen a escala de grises.
  static Future<File> convertToGrayscale(File imageFile) async {
    try {
      final img.Image? decoded = img.decodeImage(await imageFile.readAsBytes());
      if (decoded == null) {
        throw const InvalidImageFormatException('desconocido');
      }
      final img.Image grayscale = img.grayscale(decoded);
      final List<int> bytes = img.encodeJpg(grayscale, quality: _jpgQuality);
      return File(imageFile.path).writeAsBytes(bytes);
    } on InvalidImageFormatException {
      rethrow;
    } catch (e) {
      throw ImageProcessingException(
        'No se pudo convertir la imagen a escala de grises: $e',
      );
    }
  }

  /// Mejora el contraste de la imagen.
  static Future<File> enhanceContrast(File imageFile) async {
    try {
      final img.Image? decoded = img.decodeImage(await imageFile.readAsBytes());
      if (decoded == null) {
        throw const InvalidImageFormatException('desconocido');
      }
      final img.Image enhanced = img.adjustColor(decoded, contrast: 1.5);
      final List<int> bytes = img.encodeJpg(enhanced, quality: _jpgQuality);
      return File(imageFile.path).writeAsBytes(bytes);
    } on InvalidImageFormatException {
      rethrow;
    } catch (e) {
      throw ImageProcessingException(
        'No se pudo mejorar el contraste de la imagen: $e',
      );
    }
  }
}
