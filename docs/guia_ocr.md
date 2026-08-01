# Guia de OCR

[INICIO_ARCHIVO: guia_ocr.md]
# Guia de OCR

## Motor OCR Elegido

Se utiliza el motor Tesseract OCR a traves del plugin `flutter_tesseract_ocr`. Tesseract es un motor de reconocimiento optico de caracteres de codigo abierto desarrollado por HP y mantenido por Google.

**Caracteristicas de Tesseract:**
- Soporte para mas de 100 idiomas
- Motores LSTM (Long Short-Term Memory) para precision mejorada
- Procesamiento 100% local
- Sin costo de licencia (Apache License 2.0)

Documentacion oficial: https://github.com/tesseract-ocr/tesseract

## Configuracion del Plugin OCR

### Dependencia en pubspec.yaml

```yaml
dependencies:
  flutter_tesseract_ocr: ^5.0.0
```

### Inicializacion

```dart
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

class OcrService {
  Future<void> initialize() async {
    await FlutterTesseract.init();
  }
}
```

### Extraccion de Texto

```dart
Future<OcrResult> extractText(String imagePath) async {
  final text = await FlutterTesseract.runOCROnImage(
    imagePath,
    language: 'spa+eng',
  );

  return OcrResult(
    text: text,
    confidence: 0.0,
    language: 'spa+eng',
    timestamp: DateTime.now(),
  );
}
```

## Formatos de Imagen Soportados

| Formato | Extension | Notas |
|---------|-----------|-------|
| JPEG | .jpg, .jpeg | Recomendado para camara |
| PNG | .png | Soporta transparencia |
| BMP | .bmp | Sin compresion |
| TIFF | .tif, .tiff | Multi-pagina no soportada |
| WebP | .webp | Requiere compilacion nativa |

## Idiomas Soportados

El motor Tesseract soporta multiples idiomas. Los datos de idioma (archivos .traineddata) deben incluirse en la aplicacion.

### Idiomas Disponibles

| Codigo | Idioma | Tamano Aproximado |
|--------|--------|-------------------|
| spa | Espanol | 15 MB |
| eng | Ingles | 15 MB |
| fra | Frances | 15 MB |
| deu | Aleman | 15 MB |
| por | Portugues | 15 MB |
| ita | Italiano | 15 MB |

### Configuracion de Idiomas Multiples

```dart
// Configurar idiomas multiples separados por +
final result = await FlutterTesseract.runOCROnImage(
  imagePath,
  language: 'spa+eng', // Espanol e Ingles
);
```

### Incluir Datos de Idiomas

Los archivos de idioma deben colocarse en:

- Android: `android/app/src/main/assets/tessdata/`
- iOS: `ios/Runner/tessdata/`

## Optimizacion de Rendimiento

### Reduccion de Tamano de Imagen

```dart
Future<File> optimizeImage(File imageFile) async {
  final image = img.decodeImage(await imageFile.readAsBytes())!;

  // Redimensionar a maximo 1024px de ancho
  final resized = img.copyResize(image, width: 1024);

  // Codificar con calidad reducida
  final bytes = img.encodeJpg(resized, quality: 85);

  return File(imageFile.path).writeAsBytes(bytes);
}
```

### Procesamiento en Segundo Plano

```dart
Future<OcrResult> processImageInBackground(String imagePath) async {
  return compute(_runOcr, imagePath);
}

OcrResult _runOcr(String imagePath) {
  // Ejecutar OCR en isolate separado
  final text = FlutterTesseract.runOCROnImageSync(imagePath);
  return OcrResult(text: text, ...);
}
```

## Preprocesamiento de Imagenes

### Escalado

```dart
Future<File> scaleImage(File imageFile, int maxWidth) async {
  final image = img.decodeImage(await imageFile.readAsBytes())!;
  final resized = img.copyResize(image, width: maxWidth);
  final bytes = img.encodeJpg(resized);
  return File(imageFile.path).writeAsBytes(bytes);
}
```

### Rotacion

```dart
Future<File> rotateImage(File imageFile, int degrees) async {
  final image = img.decodeImage(await imageFile.readAsBytes())!;
  final rotated = img.copyRotate(image, degrees);
  final bytes = img.encodeJpg(rotated);
  return File(imageFile.path).writeAsBytes(bytes);
}
```

### Conversion a Escala de Grises

```dart
Future<File> convertToGrayscale(File imageFile) async {
  final image = img.decodeImage(await imageFile.readAsBytes())!;
  final grayscale = img.grayscale(image);
  final bytes = img.encodeJpg(grayscale);
  return File(imageFile.path).writeAsBytes(bytes);
}
```

## Limites y Restricciones

| Restriccion | Limite | Solucion |
|-------------|--------|----------|
| Tamano de imagen | 20 MB | Comprimir antes de procesar |
| Resolucion maxima | 4096x4096 px | Redimensionar imagen |
| Tiempo de procesamiento | 30 segundos | Procesar en isolate |
| Memoria disponible | Variable | Liberar recursos despues de uso |
| Idiomas simultaneos | Hasta 3 | Seleccionar idiomas optimos |

## Mejores Practicas para Obtener Resultados Precisos

1. **Iluminacion adecuada:** Asegurar que la imagen tenga buena iluminacion sin reflejos.
2. **Enfoque nítido:** La imagen debe estar en foco para que el texto sea legible.
3. **Angulo correcto:** Capturar la imagen con un angulo cercano a 0 grados.
4. **Contraste:** Asegurar que el texto tenga buen contraste con el fondo.
5. **Tamano de fuente:** Textos de al menos 12 pt son reconocidos con mayor precision.
6. **Fuente estandar:** Fuentes sans-serif como Arial o Helvetica son reconocidas mejor.
7. **Preprocesamiento:** Aplicar filtros de escala de grises y aumento de contraste.
8. **Pruebas multiples:** Procesar la imagen multiples veces con diferentes configuraciones.

---
[FIN_ARCHIVO: guia_ocr.md]
---
