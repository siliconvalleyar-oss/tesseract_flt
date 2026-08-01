# TODO - Flutter OCR App

Este documento define el contrato tecnico y funcional completo para la generacion
automatizada de la aplicacion Flutter OCR App. Sirve como especificacion ejecutable
para una IA que generara el codigo fuente completo.

---

## 1. REQUISITOS FUNCIONALES

### RF-01: Captura de Imagen con Camara
- **Descripcion:** El usuario puede capturar una foto usando la camara del dispositivo.
- **Entrada:** Usuario presiona boton "Capturar" en CameraView.
- **Salida:** Archivo de imagen guardado en directorio temporal.
- **Restricciones:**
  - Debe solicitar permiso de camara antes de abrir CameraView.
  - Debe manejar el caso de camara no disponible.
  - Debe liberar recursos de camara al salir de la vista.
- **Criterio de aceptacion:** La imagen se captura y se muestra un preview antes de procesar.

### RF-02: Seleccion de Imagen desde Galeria
- **Descripcion:** El usuario puede seleccionar una imagen desde la galeria del dispositivo.
- **Entrada:** Usuario presiona boton "Galeria" en menu principal.
- **Salida:** Ruta del archivo de imagen seleccionado.
- **Restricciones:**
  - Debe solicitar permiso de galeria/almacenamiento.
  - Debe filtrar solo archivos de imagen (JPEG, PNG, BMP, TIFF, WebP).
  - Debe manejar el caso de galeria vacia.
- **Criterio de aceptacion:** El usuario puede seleccionar una imagen valida.

### RF-03: Extraccion de Texto con OCR
- **Descripcion:** La aplicacion extrae texto de la imagen seleccionada usando motor OCR.
- **Entrada:** Ruta de archivo de imagen.
- **Salida:** Objeto OcrResult con texto, confianza, idioma y timestamp.
- **Restricciones:**
  - Debe ejecutarse en isolate separado para no bloquear UI.
  - Debe soportar idiomas espanol e ingles (spa+eng).
  - Debe tener timeout de 30 segundos.
  - Debe manejar imagenes corruptas o formato no soportado.
- **Criterio de aceptacion:** El texto extraido se muestra en ResultView con nivel de confianza.

### RF-04: Visualizacion de Texto Extraido
- **Descripcion:** Mostrar el texto extraido en pantalla de forma legible.
- **Entrada:** Objeto OcrResult.
- **Salida:** Pantalla con texto formateado, porcentaje de confianza y botones de accion.
- **Restricciones:**
  - Debe mostrar mensaje de carga mientras procesa.
  - Debe mostrar mensaje de error si el procesamiento falla.
  - Debe permitir desplazamiento vertical si el texto es largo.
- **Criterio de aceptacion:** El usuario ve el texto extraido claramente.

### RF-05: Copiar Texto al Portapapeles
- **Descripcion:** El usuario puede copiar el texto extraido al portapapeles del sistema.
- **Entrada:** Usuario presiona boton "Copiar".
- **Salida:** Texto copiado al portapapeles, mensaje de confirmacion.
- **Restricciones:**
  - Debe mostrar SnackBar de confirmacion.
  - Debe manejar error si el portapapeles no esta disponible.
- **Criterio de aceptacion:** El texto se copia correctamente y se puede pegar en otra app.

### RF-06: Guardar Texto en Archivo
- **Descripcion:** El usuario puede guardar el texto extraido en un archivo de texto local.
- **Entrada:** Usuario presiona boton "Guardar".
- **Salida:** Archivo .txt guardado en directorio de documentos.
- **Restricciones:**
  - Debe solicitar permiso de almacenamiento.
  - Debe generar nombre de archivo unico con timestamp.
  - Debe mostrar ruta del archivo guardado.
- **Criterio de aceptacion:** El archivo se guarda correctamente y se puede abrir.

### RF-07: Manejo de Permisos
- **Descripcion:** La aplicacion solicita y maneja permisos del sistema.
- **Entrada:** Accion que requiere permiso (camara, galeria, almacenamiento).
- **Salida:** Permiso concedido o denegado.
- **Restricciones:**
  - Debe solicitar permisos en tiempo de ejecucion (no en instalacion).
  - Debe mostrar dialogo explicativo antes de solicitar permiso.
  - Debe manejar el caso de permiso denegado permanentemente.
  - Debe dirigir a configuracion del sistema si el permiso fue denegado permanentemente.
- **Criterio de aceptacion:** Los permisos se solicitan correctamente y se manejan todos los casos.

---

## 2. REQUISITOS NO FUNCIONALES

### RNF-01: Rendimiento
- Tiempo de procesamiento OCR: maximo 10 segundos para imagenes de 2MB.
- Uso de memoria: maximo 150MB durante procesamiento OCR.
- Tiempo de inicio de la app: maximo 2 segundos en dispositivos de gama media.
- Tamano de la app: maximo 50MB (sin incluir datos de idioma OCR).

### RNF-02: Privacidad y Seguridad
- Procesamiento 100% local, sin envio de datos a servidores externos.
- No se debe enviar ninguna imagen a servicios en la nube.
- Los datos de usuario (textos extraidos) se almacenan solo en el dispositivo.
- No se debe obtener informacion de ubicacion.
- Cumplir con politicas de privacidad de Google y Apple.

### RNF-03: Compatibilidad
- Android: API Level 21 (Android 5.0) o superior.
- iOS: iOS 12.0 o superior.
- Flutter SDK: 3.24.0 o superior.
- Dart SDK: 3.5.0 o superior.

### RNF-04: Usabilidad
- Interfaz intuitiva que no requiera manual de usuario.
- Tiempo de respuesta de UI: maximo 100ms para cualquier accion.
- Mensajes de error claros y accionables.
- Soporte para modo portrait y landscape.
- Tamano de texto minimo: 12sp para legibilidad.

### RNF-05: Mantenibilidad
- Codigo modular con separacion de responsabilidades.
- Cobertura de tests minima: 80%.
- Documentacion de codigo con comentarios JSDoc.
- Sin codigo duplicado (DRY principle).

---

## 3. ARQUITECTURA TECNICA

### 3.1 Patron de Arquitectura

Se debe implementar el patron **MVVM (Model-View-ViewModel)** con las siguientes capas:

```
View (UI)
  |
  |  <-- Observa cambios via ChangeNotifier
  |
ViewModel (Controllers)
  |
  |  <-- Llama metodos y recibe datos
  |
Model (Models + Services)
```

### 3.2 Reglas de Arquitectura (OBLIGATORIAS)

1. **Views:** Solo contienen codigo de UI. No contienen logica de negocio.
2. **ViewModels (Controllers):** Contienen logica de presentacion y estado. Heredan de ChangeNotifier.
3. **Models:** Clases de datos inmutables (freezed o manual con copyWith).
4. **Services:** Contienen logica de negocio pura y comunicacion con APIs nativas.
5. **Utils:** Funciones auxiliares sin estado (stateless).
6. **Widgets:** Componentes reutilizables de UI.

### 3.3 Flujo de Datos (ASCII)

```
┌──────────────┐
│   CameraView │
│  GalleryView │
│ ResultView   │
└──────┬───────┘
       │
       │ User Action (capture / select / copy / save)
       │
       ▼
┌──────────────────┐
│  OcrController   │  (ChangeNotifier)
│  - isProcessing  │
│  - errorMessage  │
└──────┬───────────┘
       │
       │ processImage(imagePath)
       │
       ▼
┌──────────────────┐
│   OcrService     │
│  - extractText() │
│  - initialize()  │
└──────┬───────────┘
       │
       │ runOCROnImage(imagePath, language)
       │
       ▼
┌──────────────────┐
│ flutter_tesseract│  (Plugin nativo)
│      _ocr        │
└──────┬───────────┘
       │
       │ String text
       │
       ▼
┌──────────────────┐
│    OcrResult     │
│  - text          │
│  - confidence    │
│  - language      │
│  - timestamp     │
└──────────────────┘
```

### 3.4 Inyeccion de Dependencias

- **OBLIGATORIO:** Usar Provider para inyeccion de dependencias.
- **PROHIBIDO:** Instanciar servicios directamente en las vistas.
- **REGLAS:**
  - Todos los servicios se registran en MultiProvider en main.dart.
  - Los controladores reciben servicios por constructor.
  - Las vistas obtienen controladores via Provider.of o context.read/watch.

---

## 4. ESTRUCTURA DE ARCHIVOS EXACTA

### 4.1 Estructura de Directorios

```
lib/
  ├── main.dart
  ├── app/
  │   ├── app.dart
  │   └── routes.dart
  ├── models/
  │   └── ocr_result.dart
  ├── views/
  │   ├── camera_view.dart
  │   ├── gallery_view.dart
  │   └── result_view.dart
  ├── controllers/
  │   ├── ocr_controller.dart
  │   └── image_controller.dart
  ├── services/
  │   └── ocr_service.dart
  ├── utils/
  │   ├── permissions_helper.dart
  │   └── image_processor.dart
  ├── widgets/
  │   ├── custom_button.dart
  │   └── loading_indicator.dart
  └── exceptions/
      ├── ocr_exception.dart
      ├── permission_exception.dart
      └── image_exception.dart

assets/
  ├── images/
  │   └── placeholder.png
  └── tessdata/
      ├── spa.traineddata
      └── eng.traineddata

docs/
  ├── README.md
  ├── TODO.md
  └── (otros documentos)

test/
  ├── unit/
  │   ├── ocr_service_test.dart
  │   └── image_processor_test.dart
  └── widget/
      ├── camera_view_test.dart
      ├── gallery_view_test.dart
      └── result_view_test.dart
```

### 4.2 Convenciones de Nombres

| Tipo | Convencion | Ejemplo Correcto | Ejemplo Incorrecto |
|------|-----------|------------------|-------------------|
| Archivos Dart | snake_case | `ocr_service.dart` | `OcrService.dart` |
| Clases | PascalCase | `OcrService` | `ocrService` |
| Metodos | camelCase | `extractText` | `extract_text` |
| Variables | camelCase | `imagePath` | `image_path` |
| Constantes | camelCase | `maxWidth` | `MAX_WIDTH` |
| Privados | prefijo _ | `_processImage` | `processImage` |
| Rutas assets | snake_case | `tessdata/spa.traineddata` | `tessdata/Spa.traineddata` |

---

## 5. CONTRATOS DE CODIGO

### 5.1 Modelo: OcrResult (OBLIGATORIO)

```dart
/// Representa el resultado de una operacion de reconocimiento optico de caracteres.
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

**Reglas:**
- Todas las propiedades deben ser final.
- Debe implementar copyWith para inmutabilidad.
- Debe tener un constructor con parametros named.
- El campo confidence debe estar en rango [0.0, 1.0].

### 5.2 Servicio: OcrService (OBLIGATORIO)

```dart
/// Servicio para extraer texto de imagenes usando OCR.
abstract class OcrService {
  Future<void> initialize();
  Future<OcrResult> extractText(String imagePath);
  Future<void> dispose();
}
```

**Reglas:**
- Debe ser una clase abstracta o con implementacion concreta.
- El metodo initialize() debe llamarse antes de usar extractText().
- Debe manejar errores y lanzar excepciones tipadas.
- Debe ejecutar OCR en isolate separado.

### 5.3 Controlador: OcrController (OBLIGATORIO)

```dart
/// Controlador de logica OCR con gestion de estado.
class OcrController extends ChangeNotifier {
  final OcrService _ocrService;

  OcrController(this._ocrService);

  bool get isProcessing;
  String? get errorMessage;
  OcrResult? get lastResult;

  Future<void> processImage(String imagePath);
  void clearError();
  @override
  void dispose();
}
```

**Reglas:**
- Debe heredar de ChangeNotifier.
- Debe notificar cambios cuando el estado cambie.
- Debe manejar estados: idle, processing, success, error.
- Debe limpiar recursos en dispose().

### 5.4 Utilidad: PermissionsHelper (OBLIGATORIO)

```dart
/// Utilidad para gestion de permisos del sistema.
class PermissionsHelper {
  Future<bool> requestCameraPermission();
  Future<bool> requestStoragePermission();
  Future<bool> requestGalleryPermission();
  Future<bool> isCameraPermissionGranted();
  Future<bool> isStoragePermissionGranted();
  Future<void> openAppSettings();
}
```

**Reglas:**
- Debe usar permission_handler plugin.
- Debe solicitar permisos en tiempo de ejecucion.
- Debe manejar el caso de permiso denegado permanentemente.
- Debe ofrecer abrir configuracion del sistema.

### 5.5 Utilidad: ImageProcessor (OBLIGATORIO)

```dart
/// Utilidad para preprocesamiento de imagenes.
class ImageProcessor {
  static Future<File> optimize(File imageFile, {int maxWidth = 1024});
  static Future<File> rotate(File imageFile, int degrees);
  static Future<File> convertToGrayscale(File imageFile);
  static Future<File> enhanceContrast(File imageFile);
}
```

**Reglas:**
- Debe usar paquete `image` para manipulacion.
- Debe ser clase estatica (no requiere instancia).
- Debe optimizar imagenes antes de enviar a OCR.
- Debe preservar metadatos EXIF cuando sea posible.

---

## 6. EXCEPCIONES TIPADAS (OBLIGATORIO)

### 6.1 Jerarquia de Excepciones

```dart
// Excepcion base
abstract class OcrException implements Exception {
  final String message;
  OcrException(this.message);
}

// Excepciones especificas
class OcrInitializationException extends OcrException {}
class OcrProcessingException extends OcrException {}
class LanguageDataNotFoundException extends OcrException {}
class InvalidImageFormatException extends OcrException {}
class FileNotFoundException extends OcrException {}
class PermissionDeniedException extends OcrException {
  final Permission permission;
  PermissionDeniedException(this.permission) : super('Permiso denegado: $permission');
}
class CameraNotAvailableException extends OcrException {}
class ImageProcessingException extends OcrException {}
class StorageException extends OcrException {}
class ClipboardException extends OcrException {}
```

**Reglas:**
- Todas las excepciones deben heredar de OcrException.
- Cada excepcion debe tener un mensaje descriptivo.
- No se debe usar Exception generico.
- Las excepciones de permisos deben incluir el tipo de permiso.

### 6.2 Manejo de Errores en UI

```dart
try {
  final result = await _ocrService.extractText(imagePath);
  // Mostrar resultado
} on PermissionDeniedException catch (e) {
  _showPermissionDialog(e.permission);
} on CameraNotAvailableException {
  _showErrorDialog('Camara no disponible');
} on OcrProcessingException catch (e) {
  _showErrorDialog('Error al procesar imagen: ${e.message}');
} on InvalidImageFormatException {
  _showErrorDialog('Formato de imagen no soportado');
} on FileNotFoundException {
  _showErrorDialog('Archivo no encontrado');
} on OcrException catch (e) {
  _showErrorDialog('Error: ${e.message}');
}
```

---

## 7. INTERFACES DE USUARIO

### 7.1 Pantalla: Menu Principal

**Componentes:**
- Titulo: "OCR App"
- Subtitulo: "Extrae texto de imagenes"
- Boton "Camara" (icono de camara)
- Boton "Galeria" (icono de galeria)
- Version de la app

**Comportamiento:**
- Al presionar "Camara": solicitar permisos y navegar a CameraView.
- Al presionar "Galeria": solicitar permisos y navegar a GalleryView.

**Paleta de colores:**
- Primario: #2196F3 (azul)
- Secundario: #FF9800 (naranja)
- Fondo: #FFFFFF (blanco)
- Texto: #212121 (negro)
- Error: #F44336 (rojo)

**Tipografia:**
- Titulo: 24sp, bold
- Botones: 16sp, medium
- Texto secundario: 14sp, regular

### 7.2 Pantalla: CameraView

**Componentes:**
- Preview de camara (CameraPreview widget)
- Boton de captura (circulo grande en la parte inferior)
- Boton de cancelar (X en esquina superior izquierda)
- Indicador de permiso denegado (si aplica)

**Comportamiento:**
- Al iniciar: solicitar permiso de camara.
- Al presionar captura: tomar foto y navegar a procesamiento.
- Al presionar cancelar: volver a menu principal.
- Si no hay camara: mostrar mensaje de error.

**Restricciones:**
- No debe rotar automaticamente (bloquear orientacion portrait).
- Debe liberar camara al salir.

### 7.3 Pantalla: GalleryView

**Componentes:**
- Lista de imagenes en grilla (ImagePicker integrado)
- Boton de cancelar
- Indicador de carga

**Comportamiento:**
- Al iniciar: solicitar permiso de galeria.
- Al seleccionar imagen: procesar con OCR.
- Al presionar cancelar: volver a menu principal.

### 7.4 Pantalla: ResultView

**Componentes:**
- Texto extraido (en TextField readonly o SelectableText)
- Indicador de confianza (porcentaje)
- Boton "Copiar"
- Boton "Guardar"
- Boton "Nueva Imagen"
- Mensaje de error (si aplica)
- Indicador de carga (si esta procesando)

**Comportamiento:**
- Mostrar texto extraido con scroll vertical.
- Al presionar "Copiar": copiar texto y mostrar SnackBar.
- Al presionar "Guardar": guardar archivo y mostrar SnackBar con ruta.
- Al presionar "Nueva Imagen": volver a menu principal.

**Estados:**
- Idle: Mostrar texto o mensaje de espera.
- Processing: Mostrar indicador de carga.
- Success: Mostrar texto con botones de accion.
- Error: Mostrar mensaje de error con boton de reintentar.

---

## 8. CONFIGURACIONES ESPECIFICAS

### 8.1 pubspec.yaml (COMPLETO)

```yaml
name: flutter_ocr_app
description: Aplicacion movil de reconocimiento optico de caracteres.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.5.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # State Management
  provider: ^6.1.2

  # OCR
  flutter_tesseract_ocr: ^5.0.0

  # Camera
  camera: ^0.11.0

  # Image Picker
  image_picker: ^1.1.2

  # Permissions
  permission_handler: ^11.3.1

  # File System
  path_provider: ^2.1.4
  path: ^1.9.0

  # Clipboard
  flutter_clipboard: ^1.0.0

  # Image Processing
  image: ^4.3.0

  # UI
  cupertino_icons: ^1.0.8

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0

flutter:
  uses-material-design: true

  assets:
    - assets/images/placeholder.png
    - assets/tessdata/spa.traineddata
    - assets/tessdata/eng.traineddata
```

### 8.2 Android: AndroidManifest.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.INTERNET" />

    <application
        android:label="flutter_ocr_app"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">

        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">

            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme" />

            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>

        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>

    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT" />
            <data android:mimeType="text/plain" />
        </intent>
    </queries>

</manifest>
```

### 8.3 Android: build.gradle (Module)

```gradle
android {
    namespace 'com.example.flutter_ocr_app'
    compileSdk 34

    defaultConfig {
        applicationId "com.example.flutter_ocr_app"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0.0"
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = '1.8'
    }
}

dependencies {
    implementation "org.jetbrains.kotlin:kotlin-stdlib-jdk8:1.9.24"
}
```

### 8.4 iOS: Info.plist

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>Flutter OCR App</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>flutter_ocr_app</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$(FLUTTER_BUILD_NAME)</string>
    <key>CFBundleSignature</key>
    <string>????</string>
    <key>CFBundleVersion</key>
    <string>$(FLUTTER_BUILD_NUMBER)</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UILaunchStoryboardName</key>
    <string>LaunchScreen</string>
    <key>UIMainStoryboardFile</key>
    <string>Main</string>
    <key>UIRequiredDeviceCapabilities</key>
    <array>
        <string>armv7</string>
    </array>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
    </array>
    <key>NSCameraUsageDescription</key>
    <string>Se requiere acceso a la camara para capturar imagenes y extraer texto mediante OCR.</string>
    <key>NSPhotoLibraryUsageDescription</key>
    <string>Se requiere acceso a la galeria para seleccionar imagenes y extraer texto mediante OCR.</string>
    <key>NSPhotoLibraryAddUsageDescription</key>
    <string>Se requiere acceso para guardar imagenes procesadas.</string>
    <key>NSDocumentsFolderUsageDescription</key>
    <string>Se requiere acceso para guardar archivos de texto extraidos.</string>
</dict>
</plist>
```

### 8.5 iOS: Podfile

```ruby
platform :ios, '12.0'

ENV['FLUTTER_BUILD_DIR'] = 'build'
ENV['FLUTTER_FRAMEWORK_DIR'] = File.join(ENV['FLUTTER_ROOT'], 'bin', 'cache', 'artifacts', 'engine', 'ios')

install! 'cocoapods', :deterministic_uuids => false

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'))
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first."
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try running flutter pub get."
end

require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
  end
end
```

---

## 9. COMPORTAMIENTO ESPERADO DEL CODIGO

### 9.1 Flujo Principal Completo

```dart
// main.dart - Punto de entrada
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar servicios
  final ocrService = OcrService();
  await ocrService.initialize();

  // Ejecutar app
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OcrController(ocrService)),
        ChangeNotifierProvider(create: (_) => ImageController()),
      ],
      child: const MyApp(),
    ),
  );
}

// App principal con rutas
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter OCR App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const MainMenuView(),
    );
  }
}

// Vista del menu principal
class MainMenuView extends StatelessWidget {
  const MainMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('OCR App', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 48),
            ElevatedButton.icon(
              onPressed: () => _navigateToCamera(context),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Camara'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _navigateToGallery(context),
              icon: const Icon(Icons.photo_library),
              label: const Text('Galeria'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToCamera(BuildContext context) async {
    final permissions = PermissionsHelper();
    final granted = await permissions.requestCameraPermission();
    if (!granted) return;

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CameraView()),
    );
  }

  Future<void> _navigateToGallery(BuildContext context) async {
    final permissions = PermissionsHelper();
    final granted = await permissions.requestGalleryPermission();
    if (!granted) return;

    if (!context.mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const GalleryView()),
    );
  }
}

// Vista de camara
class CameraView extends StatefulWidget {
  const CameraView({super.key});

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _cameraController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se encontro camara')),
      );
      return;
    }

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.high,
    );

    await _cameraController!.initialize();
    if (mounted) {
      setState(() => _isInitialized = true);
    }
  }

  Future<void> _captureImage() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    final image = await _cameraController!.takePicture();
    final ocrController = context.read<OcrController>();
    await ocrController.processImage(image.path);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ResultView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Camara')),
      body: _isInitialized
          ? Stack(
              children: [
                CameraPreview(_cameraController!),
                Positioned(
                  bottom: 32,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: FloatingActionButton(
                      onPressed: _captureImage,
                      child: const Icon(Icons.camera),
                    ),
                  ),
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }
}

// Controlador OCR
class OcrController extends ChangeNotifier {
  final OcrService _ocrService;
  bool _isProcessing = false;
  String? _errorMessage;
  OcrResult? _lastResult;

  OcrController(this._ocrService);

  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  OcrResult? get lastResult => _lastResult;

  Future<void> processImage(String imagePath) async {
    _isProcessing = true;
    _errorMessage = null;
    _lastResult = null;
    notifyListeners();

    try {
      final result = await _ocrService.extractText(imagePath);
      _lastResult = result;
    } on OcrException catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Error inesperado: $e';
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}

// Servicio OCR
class OcrService {
  Future<void> initialize() async {
    await FlutterTesseract.init();
  }

  Future<OcrResult> extractText(String imagePath) async {
    final optimizedImage = await ImageProcessor.optimize(File(imagePath));

    final text = await compute(_runOcr, optimizedImage.path);

    return OcrResult(
      text: text,
      confidence: 0.0,
      language: 'spa+eng',
      timestamp: DateTime.now(),
    );
  }

  Future<String> _runOcr(String imagePath) async {
    return await FlutterTesseract.runOCROnImage(
      imagePath,
      language: 'spa+eng',
    );
  }

  Future<void> dispose() async {
    await FlutterTesseract.dispose();
  }
}
```

---

## 10. ESTANDARES DE CALIDAD

### 10.1 Cobertura de Tests (OBLIGATORIO)

| Tipo | Cobertura Minima | Archivos |
|------|------------------|----------|
| Unit Tests | 80% | `test/unit/*_test.dart` |
| Widget Tests | 70% | `test/widget/*_test.dart` |
| Integration Tests | Casos criticos | `test/integration/*_test.dart` |

### 10.2 Analisis Estatico

```bash
# Debe pasar sin errores
flutter analyze

# Formato de codigo
dart format lib/ test/

# Lints
flutter pub global activate flutter_lints
flutter analyze
```

### 10.3 Metodos de Test Obligatorios

```dart
// test/unit/ocr_service_test.dart
group('OcrService', () {
  test('initialize debe completarse sin errores', () async {
    final service = OcrService();
    await expectLater(service.initialize(), completes);
  });

  test('extractText debe retornar OcrResult valido', () async {
    final service = OcrService();
    await service.initialize();

    final result = await service.extractText('test/images/sample.jpg');
    expect(result, isA<OcrResult>());
    expect(result.text, isNotEmpty);
    expect(result.confidence, inInclusiveRange(0.0, 1.0));
  });

  test('extractText debe lanzar FileNotFoundException para archivo inexistente', () async {
    final service = OcrService();
    await service.initialize();

    expect(() => service.extractText('nonexistent.jpg'), throwsA(isA<FileNotFoundException>()));
  });
});

// test/widget/result_view_test.dart
testWidgets('ResultView muestra texto extraido', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: ChangeNotifierProvider(
        create: (_) => OcrController(MockOcrService()),
        child: const ResultView(),
      ),
    ),
  );

  expect(find.text('Resultado OCR'), findsOneWidget);
});
```

---

## 11. PAQUETES Y VERSIONES EXACTAS

### 11.1 Dependencias (pubspec.yaml)

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  provider: ^6.1.2

  # OCR Engine
  flutter_tesseract_ocr: ^5.0.0

  # Camera
  camera: ^0.11.0

  # Image Picker
  image_picker: ^1.1.2

  # Permissions
  permission_handler: ^11.3.1

  # File System
  path_provider: ^2.1.4
  path: ^1.9.0

  # Clipboard
  flutter_clipboard: ^1.0.0

  # Image Processing
  image: ^4.3.0

  # Icons
  cupertino_icons: ^1.0.8
```

### 11.2 Dependencias de Desarrollo

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  mockito: ^5.4.4
  build_runner: ^2.4.9
  freezed: ^2.5.2
```

---

## 12. CHECKLIST DE GENERACION

### Archivos de Codigo Fuente

- [ ] `lib/main.dart` - Punto de entrada, configuracion de providers
- [ ] `lib/app/app.dart` - Configuracion de tema y rutas
- [ ] `lib/models/ocr_result.dart` - Modelo de datos OcrResult
- [ ] `lib/views/camera_view.dart` - Vista de captura con camara
- [ ] `lib/views/gallery_view.dart` - Vista de seleccion de galeria
- [ ] `lib/views/result_view.dart` - Vista de resultado OCR
- [ ] `lib/controllers/ocr_controller.dart` - Controlador OCR
- [ ] `lib/controllers/image_controller.dart` - Controlador de imagenes
- [ ] `lib/services/ocr_service.dart` - Servicio OCR
- [ ] `lib/utils/permissions_helper.dart` - Helper de permisos
- [ ] `lib/utils/image_processor.dart` - Procesador de imagenes
- [ ] `lib/widgets/custom_button.dart` - Boton personalizado
- [ ] `lib/widgets/loading_indicator.dart` - Indicador de carga
- [ ] `lib/exceptions/ocr_exception.dart` - Excepciones base
- [ ] `lib/exceptions/permission_exception.dart` - Excepciones de permisos
- [ ] `lib/exceptions/image_exception.dart` - Excepciones de imagen

### Archivos de Configuracion

- [ ] `pubspec.yaml` - Dependencias y assets
- [ ] `android/app/src/main/AndroidManifest.xml` - Permisos Android
- [ ] `android/app/build.gradle` - Configuracion Android
- [ ] `android/build.gradle` - Configuracion del proyecto Android
- [ ] `ios/Runner/Info.plist` - Permisos iOS
- [ ] `ios/Podfile` - Dependencias iOS
- [ ] `analysis_options.yaml` - Reglas de analisis

### Archivos de Assets

- [ ] `assets/images/placeholder.png` - Imagen placeholder
- [ ] `assets/tessdata/spa.traineddata` - Datos idioma espanol
- [ ] `assets/tessdata/eng.traineddata` - Datos idioma ingles

### Archivos de Test

- [ ] `test/unit/ocr_service_test.dart` - Tests unitarios OCR
- [ ] `test/unit/image_processor_test.dart` - Tests unitarios imagen
- [ ] `test/widget/camera_view_test.dart` - Tests widgets camara
- [ ] `test/widget/gallery_view_test.dart` - Tests widgets galeria
- [ ] `test/widget/result_view_test.dart` - Tests widgets resultado

### Documentacion

- [ ] `README.md` - Documentacion principal
- [ ] `TODO.md` - Este documento
- [ ] `docs/guia_instalacion.md` - Guia de instalacion
- [ ] `docs/guia_desarrollo.md` - Guia de desarrollo
- [ ] `docs/guia_ocr.md` - Guia de OCR
- [ ] `docs/api_reference.md` - Referencia de API
- [ ] `docs/guia_publicacion.md` - Guia de publicacion
- [ ] `docs/guia_contribucion.md` - Guia de contribucion
- [ ] `docs/CHANGELOG.md` - Historial de cambios
- [ ] `docs/checklist_desarrollo.md` - Checklist de desarrollo

---

## 13. CRITERIOS DE ACEPTACION FINALES

### 13.1 Compilacion

- [ ] `flutter analyze` pasa sin errores.
- [ ] `flutter build apk --debug` compila sin errores.
- [ ] `flutter build ios --debug` compila sin errores (en macOS).

### 13.2 Funcionalidad

- [ ] La app se inicia en menos de 2 segundos.
- [ ] Los permisos se solicitan correctamente.
- [ ] La camara se abre y captura imagenes.
- [ ] La galeria abre y selecciona imagenes.
- [ ] El OCR extrae texto correctamente de imagenes claras.
- [ ] El texto se copia al portapapeles.
- [ ] El texto se guarda en archivo .txt.
- [ ] Los errores se manejan gracefully con mensajes claros.

### 13.3 Rendimiento

- [ ] OCR procesa imagen de 2MB en menos de 10 segundos.
- [ ] Uso de memoria menor a 150MB durante OCR.
- [ ] UI responde en menos de 100ms.
- [ ] No hay memory leaks (verificar con DevTools).

### 13.4 Privacidad

- [ ] No se envian imagenes a servidores externos.
- [ ] No se obtiene ubicacion del usuario.
- [ ] Los datos se almacenan solo localmente.

---

## 14. NOTAS FINALES PARA LA IA

1. **NO omitir ningun archivo** listado en la seccion 12.
2. **NO usar emojis** ni caracteres especiales UTF-8 en el codigo.
3. **Seguir estrictamente** las convenciones de nombres y estructura.
4. **Implementar todas las excepciones** tipadas definidas en la seccion 6.
5. **Usar Provider** para inyeccion de dependencias (NO GetIt ni otros).
6. **Ejecutar OCR en isolate** usando `compute()` para no bloquear UI.
7. **Incluir comentarios JSDoc** en todas las clases y metodos publicos.
8. **Manejar todos los errores** con try-catch y excepciones tipadas.
9. **Usar const constructors** siempre que sea posible.
10. **No hardcodear** valores magicos; usar constantes con nombres descriptivos.

---
[FIN_ARCHIVO: TODO.md]
---
