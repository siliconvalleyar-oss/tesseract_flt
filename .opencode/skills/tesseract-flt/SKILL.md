---
name: tesseract-flt
description: Workflow y comandos del proyecto Flutter de OCR "tesseract_flt" (captura con cámara, galería, extracción de texto con Tesseract, resultado copiar/compartir/guardar). Use when working on this OCR app: build, analyze, test, install on emulator/phone, launcher icons, splash animation, or troubleshooting the flutter_tesseract_ocr plugin / Gradle / JDK.
---

# tesseract_flt — OCR app (Flutter)

Aplicación de OCR: cámara + galería + Tesseract (`spa+eng`), arquitectura MVVM con Provider. Especificación en `docs/TODO.md`.

## Entorno (importante)

- Flutter 3.44.7 / Dart 3.12.2, AGP 9.0.1 (`android.newDsl=false` en `gradle.properties`).
- El `java` del PATH es un JRE 25 sin `javac`. Flutter usa JDK 21 ya configurado: `flutter config --jdk-dir /usr/lib/jvm/java-21-openjdk-amd64`.
- Plugin `flutter_tesseract_ocr 0.4.31`: su `build.gradle` usaba `jcenter()` (eliminado en Gradle 9). Ya está parcheado en `~/.pub-cache/hosted/pub.dev/flutter_tesseract_ocr-0.4.31/android/build.gradle` (backup en `build.gradle.bak`). Si se limpia el pub-cache, reaplicar el patch (quitar el bloque `buildscript { ... jcenter() ... }`).
- El plugin no expone confianza OCR ni metadatos; la confianza se estima por heurística.
- API real del plugin: `FlutterTesseractOcr.extractText(path, language: 'spa+eng', args: {'psm': '3'})`. Los docs del proyecto citan una API obsoleta (`FlutterTesseract.runOCROnImage`), no usarla.
- El plugin incluye ABI `x86_64` (emulador) y `arm64-v8a` (móvil físico).

## Comandos

```bash
flutter pub get
flutter analyze                 # debe dar "No issues found!"
dart format lib test            # formatear
flutter test                    # 2 tests: OcrResult.copyWith + MainMenuView
flutter build apk --debug       # APK en build/app/outputs/flutter-apk/app-debug.apk
```

Instalar SIN borrar datos (`-r` = reinstall, conserva datos):

```bash
adb -s emulator-5554 install -r build/app/outputs/flutter-apk/app-debug.apk
adb -s 192.168.1.33:35959 install -r build/app/outputs/flutter-apk/app-debug.apk
```

Dispositivos: emulador `emulator-5554` (DicomEmulator, API 34) y móvil Redmi `192.168.1.33:35959` (Android 16).

Lanzar y verificar:

```bash
adb -s <device> shell am force-stop com.example.tesseract_flt
adb -s <device> shell am start -n com.example.tesseract_flt/.MainActivity
adb -s <device> shell dumpsys activity activities | grep topResumedActivity
```

## Verificar UI sin capturas (debug)

El modelo no lee imágenes; usar el VM service de Dart:

```bash
VM=$(adb -s emulator-5554 logcat -d | grep -oE "http://127.0.0.1:[0-9]+/[A-Za-z0-9_=]+/" | tail -1)
PORT=$(echo "$VM" | grep -oE ':[0-9]+/' | tr -d ':/'); TOKEN=$(echo "$VM" | sed 's|.*:[0-9]*/||;s|/$||')
adb -s emulator-5554 forward tcp:$PORT tcp:$PORT
ISOLATE=$(curl -s "http://127.0.0.1:$PORT/$TOKEN/getVM" | python3 -c "import sys,json;d=json.load(sys.stdin);print([i['id'] for i in d['result']['isolates'] if i['name']=='main'][0])")
curl -s "http://127.0.0.1:$PORT/$TOKEN/ext.flutter.debugDumpApp?isolateId=$ISOLATE"
```

Si el isolate aparece "Collected", releer el VM service más reciente del logcat (la app se relanzó).

## Probar OCR vía galería

1. Preparar imagen con texto: `python3 -c "...PIL..."` y `adb push img.png /sdcard/Pictures/`.
2. `adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/img.png`.
3. Tocar "Galeria" (≈ x=535,y=1216 en 1080x2400) — abre el photo picker del sistema; tocar la imagen.
4. La app corre OCR y navega a ResultView (verificar con debugDumpApp).

## Icono del launcher

- Fuente: `assets/icon_launcher.svg` (minimalista: #2196F3 + "OCR" blanco + barra de escaneo).
- Regenerar PNGs: `rsvg-convert -w 1024 -h 1024 assets/icon_launcher.svg -o assets/icon_launcher.png` (idem `icon_launcher_foreground.svg`).
- Aplicar: `dart run flutter_launcher_icons` (config en `pubspec.yaml`).
- `assets/icon_launcher.png` debe estar en la lista `flutter.assets` del pubspec (se usa en el splash).

## Splash (la presentación)

`lib/views/splash_screen.dart`: `initialRoute: AppRoutes.splash`, duración 4 s. El icono (Image.asset del PNG) se agranda/achica desde el centro con `_pulseScale` (1.0→1.5→0.7→1.0 vía TweenSequence) durante 4 s y desciende 90 px durante los primeros 3 s (`dy = 90 * easeOutCubic * (t/0.75)`). Luego `Navigator.pushReplacementNamed(AppRoutes.mainMenu)`.

## Trampas conocidas

- `MaterialApp` NO debe tener `home:` y ruta `'/'` en `routes` a la vez → ErrorWidget (fondo rojo/letras amarillas). Usar `initialRoute`.
- `uiautomator dump` no muestra texto de Flutter (sin semántica); no usarlo para verificar Flutter.
- `Settings` de permisos de galería: `permission_handler` usa `READ_MEDIA_IMAGES` en Android 13+; se importa con prefijo `ph.` para no chocar con `ImagePicker`.
- Guardado de texto: intenta `/sdcard/Documents/tesseract`, fallback a `getApplicationDocumentsDirectory()`.
