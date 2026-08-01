# Aprendizajes del desarrollo

Documento vivo con lo aprendido durante el desarrollo de `tesseract_flt`
(aplicación OCR para Flutter). Complementa la especificación en `TODO.md`.

## Entorno

| Item | Valor |
| --- | --- |
| Flutter | 3.44.7 (stable) |
| Dart | 3.12.2 |
| Android Gradle Plugin | 9.0.1 (`android.newDsl=false`) |
| JDK | 21 (`/usr/lib/jvm/java-21-openjdk-amd64`) — el `java` del PATH es un JRE 25 sin `javac` |
| Dispositivos | emulador `DicomEmulator` (`emulator-5554`, API 34) y Redmi `192.168.1.33:35959` (Android 16) |

## Flutter + Tesseract (flutter_tesseract_ocr 0.4.31)

- La documentación del proyecto (`docs/`) citaba la API obsoleta del paquete
  (`flutter_tesseract_ocr ^5.0.0`, `FlutterTesseract.runOCROnImage`). La API
  real del paquete publicado es:
  `FlutterTesseractOcr.extractText(imagePath, language: 'spa+eng', args: {'psm': '3'})`.
- El paquete requiere dos assets:
  - `assets/tessdata/*.traineddata` (`spa` y `eng`).
  - `assets/tessdata_config.json` con la lista de archivos, ej. `["eng.traineddata","spa.traineddata"]`.
- `minSdkVersion = 24` (default de Flutter) es compatible con el plugin (usa 21).
- El AAR incluye librerías nativas para `x86_64` (emulador) y `arm64-v8a` (móvil).
- No expone confianza OCR ni metadatos: la confianza se estima por heurística
  (longitud del texto). Nombres de archivo: `tesseract(YYYYMMDD_HHmm).txt`.

## Parches necesarios para compilar

1. **`jcenter()` eliminado en Gradle 9**: el `build.gradle` del plugin usaba
   `jcenter()` en su bloque `buildscript`. Parche aplicado en
   `~/.pub-cache/hosted/pub.dev/flutter_tesseract_ocr-0.4.31/android/build.gradle`
   (se eliminó el bloque `buildscript`; backup en `build.gradle.bak`).
   ⚠️ Reaplicar si se limpia el pub-cache.
2. **JDK 25 = JRE sin `javac`**: Gradle fallaba con
   "Toolchain ... does not provide the required capabilities: [JAVA_COMPILER]".
   Solución: `flutter config --jdk-dir /usr/lib/jvm/java-21-openjdk-amd64`.

## Errores encontrados y resueltos

| Síntoma | Causa | Solución |
| --- | --- | --- |
| Pantalla roja/amarilla: assertion `'home == null \|\| !routes.containsKey(Navigator.defaultRouteName)'` | `MaterialApp` con `home:` y ruta `'/'` en `routes` | Usar `initialRoute: AppRoutes.splash` (sin `home`) en `lib/app/app.dart` |
| `uiautomator dump` sin texto | Flutter no expone el árbol de semántica sin un servicio de accesibilidad | No usar uiautomator para verificar Flutter; usar el VM service de Dart |
| `Could not find method jcenter()` | Gradle 9 eliminó `jcenter()` | Parche en pub-cache (ver arriba) |

## Verificación de UI sin capturas de pantalla

El modelo de IA no lee imágenes, así que la verificación usa el VM service:

```bash
adb -s emulator-5554 logcat -d | grep -oE "http://127.0.0.1:[0-9]+/[A-Za-z0-9_=]+/" | tail -1
adb -s emulator-5554 forward tcp:<PORT> tcp:<PORT>
curl "http://127.0.0.1:<PORT>/<TOKEN>/getVM"                       # isolate main
curl "http://127.0.0.1:<PORT>/<TOKEN>/ext.flutter.debugDumpApp?isolateId=<ID>"
```

Si el isolate aparece como `Collected`, la app se relanzó: releer el VM service
más reciente del logcat.

## Probar OCR de extremo a extremo

1. Generar imagen de prueba con texto (PIL).
2. `adb push` a `/sdcard/Pictures/` + broadcast `MEDIA_SCANNER_SCAN_FILE`.
3. En la app: Galería → el sistema abre el photo picker → seleccionar la imagen.
4. La app optimiza la imagen (resize 1024 px, JPEG 85, grises + contraste) y ejecuta Tesseract.
5. Verificar ResultView con `debugDumpApp` (vista con copiar/compartir/guardar).

## Icono del launcher

- `assets/icon_launcher.svg` es la fuente de verdad (minimalista: #2196F3,
  "OCR" blanco, barra de escaneo).
- Generación: `rsvg-convert` → PNG 1024; foreground adaptativo con fondo `#2196F3`.
- `dart run flutter_launcher_icons` (config en `pubspec.yaml`) regenera los
  mipmaps y el icono adaptativo (XML v26).
- El PNG del icono también se usa en el splash → debe estar en `flutter.assets`.

## Splash (la presentación)

- `initialRoute: AppRoutes.splash`; duración 4 s.
- El icono se agranda/achica desde el centro (`_pulseScale` TweenSequence
  1.0 → 1.5 → 0.7 → 1.0) durante 4 s = "adelante, atrás, vuelve adelante".
- Desciende 90 px durante los primeros 3 s (75% del controlador, easeOutCubic).
- Al terminar navega al menú principal con `pushReplacementNamed`.

## Comandos útiles

```bash
flutter analyze                 # debe salir sin issues
dart format lib test            # formatear
flutter test                    # 2 tests (modelo + menú)
flutter build apk --debug
adb -s <device> install -r build/app/outputs/flutter-apk/app-debug.apk
```
