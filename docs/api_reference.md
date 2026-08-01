# API Reference

[INICIO_ARCHIVO: api_reference.md]
# API Reference

## Clases Principales

### OcrResult

Representa el resultado de una operacion de reconocimiento optico de caracteres.

```dart
class OcrResult {
  final String text;
  final double confidence;
  final String language;
  final DateTime timestamp;

  OcrResult({
    required this.text,
    required this.confidence,
    required this.language,
    required this.timestamp,
  });

  OcrResult copyWith({
    String? text,
    double? confidence,
    String? language,
    DateTime? timestamp,
  });
}
```

#### Propiedades

| Propiedad | Tipo | Descripcion |
|-----------|------|-------------|
| text | String | Texto extraido de la imagen |
| confidence | double | Nivel de confianza del reconocimiento (0.0 a 1.0) |
| language | String | Idioma(s) utilizados para el reconocimiento |
| timestamp | DateTime | Fecha y hora del procesamiento |

#### Metodos

##### copyWith

Crea una nueva instancia de OcrResult con los valores especificados reemplazados.

```dart
OcrResult copyWith({
  String? text,
  double? confidence,
  String? language,
  DateTime? timestamp,
});
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| text | String | No | Nuevo texto extraido |
| confidence | double | No | Nuevo nivel de confianza |
| language | String | No | Nuevo idioma |
| timestamp | DateTime | No | Nueva fecha y hora |

**Retorna:** Una nueva instancia de OcrResult con los valores actualizados.

---

### OcrService

Servicio responsable de la comunicacion con el motor OCR.

```dart
class OcrService {
  Future<void> initialize();
  Future<OcrResult> extractText(String imagePath);
  Future<void> dispose();
}
```

#### Metodos

##### initialize

Inicializa el motor OCR y carga los datos de idioma necesarios.

```dart
Future<void> initialize();
```

**Retorna:** Future<void>

**Lanza:**
- `OcrInitializationException` - Si el motor OCR no se puede inicializar
- `LanguageDataNotFoundException` - Si los datos de idioma no estan disponibles

##### extractText

Extrae texto de una imagen utilizando el motor OCR.

```dart
Future<OcrResult> extractText(String imagePath);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imagePath | String | Si | Ruta absoluta al archivo de imagen |

**Retorna:** Future<OcrResult> - Resultado del reconocimiento

**Lanza:**
- `FileNotFoundException` - Si la imagen no existe en la ruta especificada
- `OcrProcessingException` - Si ocurre un error durante el procesamiento
- `InvalidImageFormatException` - Si el formato de imagen no es soportado

##### dispose

Libera los recursos utilizados por el servicio OCR.

```dart
Future<void> dispose();
```

**Retorna:** Future<void>

---

### OcrController

Controlador que gestiona el estado y la logica de operaciones OCR.

```dart
class OcrController extends ChangeNotifier {
  final OcrService _ocrService;
  bool _isProcessing = false;
  String? _errorMessage;

  OcrController(this._ocrService);

  bool get isProcessing;
  String? get errorMessage;

  Future<OcrResult?> processImage(String imagePath);
  void clearError();
}
```

#### Propiedades

| Propiedad | Tipo | Descripcion |
|-----------|------|-------------|
| isProcessing | bool | Indica si hay una operacion OCR en progreso |
| errorMessage | String? | Mensaje de error si ocurrio un problema |

#### Metodos

##### processImage

Procesa una imagen para extraer texto.

```dart
Future<OcrResult?> processImage(String imagePath);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imagePath | String | Si | Ruta al archivo de imagen |

**Retorna:** Future<OcrResult?> - Resultado del reconocimiento o null si fallo

##### clearError

Limpia el mensaje de error actual.

```dart
void clearError();
```

---

### PermissionsHelper

Utilidad para gestionar permisos del sistema.

```dart
class PermissionsHelper {
  Future<bool> requestCameraPermission();
  Future<bool> requestStoragePermission();
  Future<bool> requestGalleryPermission();
  Future<Map<Permission, PermissionStatus>> requestAllPermissions();
}
```

#### Metodos

##### requestCameraPermission

Solicita permiso para acceder a la camara.

```dart
Future<bool> requestCameraPermission();
```

**Retorna:** Future<bool> - true si el permiso fue concedido

##### requestStoragePermission

Solicita permiso para acceder al almacenamiento.

```dart
Future<bool> requestStoragePermission();
```

**Retorna:** Future<bool> - true si el permiso fue concedido

##### requestGalleryPermission

Solicita permiso para acceder a la galeria de imagenes.

```dart
Future<bool> requestGalleryPermission();
```

**Retorna:** Future<bool> - true si el permiso fue concedido

---

### ImageProcessor

Utilidad para preprocesar imagenes antes del reconocimiento OCR.

```dart
class ImageProcessor {
  static Future<File> optimize(File imageFile);
  static Future<File> rotate(File imageFile, int degrees);
  static Future<File> convertToGrayscale(File imageFile);
  static Future<File> enhanceContrast(File imageFile);
}
```

#### Metodos

##### optimize

Optimiza una imagen para procesamiento OCR (redimensiona y comprime).

```dart
static Future<File> optimize(File imageFile);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imageFile | File | Si | Archivo de imagen a optimizar |

**Retorna:** Future<File> - Archivo de imagen optimizado

##### rotate

Rota una imagen el numero de grados especificado.

```dart
static Future<File> rotate(File imageFile, int degrees);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imageFile | File | Si | Archivo de imagen a rotar |
| degrees | int | Si | Grados de rotacion (90, 180, 270) |

**Retorna:** Future<File> - Archivo de imagen rotado

##### convertToGrayscale

Convierte una imagen a escala de grises.

```dart
static Future<File> convertToGrayscale(File imageFile);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imageFile | File | Si | Archivo de imagen a convertir |

**Retorna:** Future<File> - Archivo de imagen en escala de grises

##### enhanceContrast

Mejora el contraste de una imagen.

```dart
static Future<File> enhanceContrast(File imageFile);
```

**Parametros:**

| Parametro | Tipo | Obligatorio | Descripcion |
|-----------|------|-------------|-------------|
| imageFile | File | Si | Archivo de imagen a mejorar |

**Retorna:** Future<File> - Archivo de imagen con contraste mejorado

---

## Ejemplos de Uso

### Ejemplo Completo de Uso

```dart
import 'package:flutter/material.dart';
import 'package:flutter_ocr_app/services/ocr_service.dart';
import 'package:flutter_ocr_app/utils/permissions_helper.dart';

class OcrExample extends StatefulWidget {
  @override
  _OcrExampleState createState() => _OcrExampleState();
}

class _OcrExampleState extends State<OcrExample> {
  final OcrService _ocrService = OcrService();
  final PermissionsHelper _permissionsHelper = PermissionsHelper();
  OcrResult? _result;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _ocrService.initialize();
    await _permissionsHelper.requestAllPermissions();
  }

  Future<void> _processImage(String imagePath) async {
    setState(() => _isProcessing = true);

    try {
      final result = await _ocrService.extractText(imagePath);
      setState(() => _result = result);
    } catch (e) {
      // Manejar error
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}
```

### Ejemplo de Gestion de Errores

```dart
Future<void> processWithErrorHandling(String imagePath) async {
  try {
    final result = await _ocrService.extractText(imagePath);
    // Procesar resultado
  } on PermissionDeniedException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Permiso denegado: ${e.permission}')),
    );
  } on CameraNotAvailableException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Camara no disponible')),
    );
  } on OcrProcessingException catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error OCR: ${e.message}')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error desconocido')),
    );
  }
}
```

## Manejo de Excepciones

### Excepciones Personalizadas

```dart
class OcrException implements Exception {
  final String message;
  OcrException(this.message);
}

class OcrInitializationException extends OcrException {
  OcrInitializationException(String message) : super(message);
}

class OcrProcessingException extends OcrException {
  OcrProcessingException(String message) : super(message);
}

class LanguageDataNotFoundException extends OcrException {
  LanguageDataNotFoundException(String language)
      : super('Datos de idioma no encontrados: $language');
}

class InvalidImageFormatException extends OcrException {
  InvalidImageFormatException(String format)
      : super('Formato de imagen no soportado: $format');
}

class FileNotFoundException extends OcrException {
  FileNotFoundException(String path) : super('Archivo no encontrado: $path');
}

class PermissionDeniedException extends OcrException {
  final Permission permission;
  PermissionDeniedException(this.permission)
      : super('Permiso denegado: $permission');
}

class CameraNotAvailableException extends OcrException {
  CameraNotAvailableException() : super('Camara no disponible');
}
```

---
[FIN_ARCHIVO: api_reference.md]
---
