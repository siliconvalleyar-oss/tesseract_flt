import 'ocr_exception.dart';

/// El formato del archivo de imagen no es soportado por el OCR.
class InvalidImageFormatException extends OcrException {
  const InvalidImageFormatException(String format)
    : super('Formato de imagen no soportado: $format');
}

/// Error al preprocesar una imagen (escalado, rotacion, filtros).
class ImageProcessingException extends OcrException {
  const ImageProcessingException([
    super.message = 'Error al procesar la imagen.',
  ]);
}
