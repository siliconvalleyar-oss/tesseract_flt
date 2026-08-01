# Guia de Desarrollo

[INICIO_ARCHIVO: guia_desarrollo.md]
# Guia de Desarrollo

## Estructura de Carpetas Detallada

```
lib/
  ├── main.dart                          # Punto de entrada de la aplicacion
  ├── models/
  │   └── ocr_result.dart                # Modelo de datos para resultados OCR
  ├── views/
  │   ├── camera_view.dart               # Vista de captura con camara
  │   ├── gallery_view.dart              # Vista de seleccion de galeria
  │   └── result_view.dart               # Vista de resultado del OCR
  ├── controllers/
  │   ├── ocr_controller.dart            # Controlador de logica OCR
  │   └── image_controller.dart          # Controlador de gestion de imagenes
  ├── services/
  │   └── ocr_service.dart               # Servicio de integracion con motor OCR
  ├── utils/
  │   ├── permissions_helper.dart        # Utilidad para gestion de permisos
  │   └── image_processor.dart           # Utilidad para preprocesamiento de imagenes
  └── widgets/
      ├── custom_button.dart             # Boton personalizado reutilizable
      └── loading_indicator.dart         # Indicador de carga personalizado
```

## Explicacion de Cada Componente

### main.dart

Es el punto de entrada de la aplicacion. Configura la navegacion inicial y provee los servicios globales necesarios.

### Models

#### ocr_result.dart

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
  }) {
    return OcrResult(
      text: text ?? this.text,
      confidence: confidence ?? this.confidence,
      language: language ?? this.language,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
```

### Views

Las vistas representan la interfaz de usuario de cada pantalla de la aplicacion.

#### camera_view.dart

Responsable de mostrar el preview de la camara, capturar la imagen y navegar al resultado.

#### gallery_view.dart

Responsable de acceder a la galeria de imagenes, seleccionar una imagen y procesarla con OCR.

#### result_view.dart

Responsable de mostrar el texto extraido, ofrecer opciones de copiar y guardar.

### Controllers

#### ocr_controller.dart

Gestiona la comunicacion entre las vistas y el servicio OCR. Maneja el estado de procesamiento y los errores.

```dart
class OcrController extends ChangeNotifier {
  final OcrService _ocrService;
  bool _isProcessing = false;
  String? _errorMessage;

  OcrController(this._ocrService);

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;

  Future<OcrResult?> processImage(String imagePath) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _ocrService.extractText(imagePath);
      _isProcessing = false;
      notifyListeners();
      return result;
    } catch (e) {
      _errorMessage = e.toString();
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }
}
```

### Services

#### ocr_service.dart

Encapsula la logica de integracion con el motor OCR. Gestiona la configuracion del motor y la extraccion de texto.

```dart
class OcrService {
  Future<OcrResult> extractText(String imagePath) async {
    // Implementacion de extraccion de texto
  }

  Future<void> initialize() async {
    // Inicializacion del motor OCR
  }
}
```

### Utils

#### permissions_helper.dart

Gestiona la solicitud de permisos de camara, almacenamiento y galeria.

#### image_processor.dart

Contiene funciones para preprocesar imagenes antes de enviarlas al motor OCR (escalado, rotacion, filtrado).

### Widgets

#### custom_button.dart

Boton personalizado con estilo consistente en toda la aplicacion.

#### loading_indicator.dart

Indicador de carga con animacion personalizada.

## Flujo de Trabajo de la Aplicacion

```
┌─────────────────┐
│   Pantalla Inicial │
└────────┬────────┘
         │
    ┌────▼────┐
    │ Menu Principal │
    └────┬────┘
         │
    ┌────┴────────────────┐
    │                     │
┌───▼────┐           ┌────▼────┐
│ Camara │           │ Galeria │
└───┬────┘           └────┬────┘
    │                     │
    └──────┬──────────────┘
           │
    ┌──────▼──────┐
    │ Preprocesar │
    │   Imagen    │
    └──────┬──────┘
           │
    ┌──────▼──────┐
    │ Procesar OCR│
    └──────┬──────┘
           │
    ┌──────▼──────┐
    │   Resultado │
    └──────┬──────┘
           │
    ┌──────┴──────────────┐
    │                     │
┌───▼────┐           ┌────▼────┐
│ Copiar │           │ Guardar │
└────────┘           └────────┘
```

## Gestion de Estado

Se utiliza el patron ChangeNotifier con Provider para la gestion de estado. Esto permite una comunicacion reactiva entre la UI y la logica de negocio.

```dart
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OcrController(OcrService())),
        ChangeNotifierProvider(create: (_) => ImageController()),
      ],
      child: const MyApp(),
    ),
  );
}
```

## Manejo de Errores

Se implementa un manejo de errores estructurado:

```dart
try {
  final result = await _ocrService.extractText(imagePath);
} on PermissionDeniedException catch (e) {
  // Manejar permiso denegado
  _showPermissionDialog();
} on CameraNotAvailableException catch (e) {
  // Manejar camara no disponible
  _showCameraErrorDialog();
} on OcrProcessingException catch (e) {
  // Manejar error de procesamiento OCR
  _showOcrErrorDialog();
} catch (e) {
  // Manejar error generico
  _showGenericErrorDialog();
}
```

## Pruebas Unitarias y de Widgets

### Pruebas Unitarias

```dart
test('OcrResult copyWith funciona correctamente', () {
  final result = OcrResult(
    text: 'Hola Mundo',
    confidence: 0.95,
    language: 'spa',
    timestamp: DateTime(2024, 1, 1),
  );

  final copied = result.copyWith(text: 'Nuevo Texto');
  expect(copied.text, 'Nuevo Texto');
  expect(copied.confidence, 0.95);
});
```

### Pruebas de Widgets

```dart
testWidgets('ResultView muestra el texto extraido', (tester) async {
  await tester.pumpWidget(const MaterialApp(home: ResultView()));

  expect(find.text('Resultado OCR'), findsOneWidget);
});
```

## Buenas Practicas Implementadas

- Separacion de responsabilidades (MVVM)
- Inyeccion de dependencias
- Manejo de errores excepciones personalizadas
- Codigo limpio y legible
- Comentarios JSDoc en funciones publicas
- Const constructores donde sea posible
- Uso de const para widgets estaticos
- Evitacion de magic numbers
- Nombres descriptivos para variables y funciones
- Arquitectura escalable y mantenible

---
[FIN_ARCHIVO: guia_desarrollo.md]
---
