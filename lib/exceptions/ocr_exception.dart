/// Excepcion base de la aplicacion. Todas las excepciones tipadas
/// deben heredar de esta clase.
abstract class OcrException implements Exception {
  final String message;

  const OcrException(this.message);

  @override
  String toString() => message;
}

/// Error al inicializar el motor OCR.
class OcrInitializationException extends OcrException {
  const OcrInitializationException([
    super.message = 'No se pudo inicializar el motor OCR.',
  ]);
}

/// Error durante el procesamiento OCR de una imagen.
class OcrProcessingException extends OcrException {
  const OcrProcessingException([
    super.message = 'Error al procesar la imagen con OCR.',
  ]);
}

/// Los datos de idioma requeridos no estan disponibles.
class LanguageDataNotFoundException extends OcrException {
  LanguageDataNotFoundException(String language)
    : super('Datos de idioma no encontrados: $language');
}

/// El archivo de imagen no existe en la ruta indicada.
class FileNotFoundException extends OcrException {
  FileNotFoundException(String path) : super('Archivo no encontrado: $path');
}

/// Error al guardar o acceder a archivos locales.
class StorageException extends OcrException {
  const StorageException([super.message = 'Error al guardar el archivo.']);
}

/// Error al acceder al portapapeles del sistema.
class ClipboardException extends OcrException {
  const ClipboardException([
    super.message = 'Error al acceder al portapapeles.',
  ]);
}

/// No hay camara disponible en el dispositivo.
class CameraNotAvailableException extends OcrException {
  const CameraNotAvailableException([super.message = 'Camara no disponible.']);
}
