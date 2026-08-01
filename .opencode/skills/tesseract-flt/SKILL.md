---
name: tesseract-flt
description: Workflow y comandos del proyecto Flutter de OCR "tesseract_flt" (captura con cámara, galería, extracción de texto con Tesseract, resultado copiar/compartir/guardar, estética Liquid Glass con dark/light). Use when working on this OCR app: build, analyze, test, install on emulator/phone, launcher icons, splash animation, Liquid Glass UI, theme toggle, or troubleshooting the flutter_tesseract_ocr plugin / Gradle / JDK / VM service verification.
---

# tesseract_flt — OCR app (Flutter)

Aplicación de OCR: cámara + galería + Tesseract (`spa+eng`), arquitectura MVVM con Provider. Especificación en `docs/TODO.md`. UI con estética "Liquid Glass" (glassmorphism + gradientes + toggle dark/light con reveal radial).

## Entorno (importante)

- Flutter 3.44.7 / Dart 3.12.2, AGP 9.0.1 (`android.newDsl=false` en `gradle.properties`).
- El `java` del PATH es un JRE 25 sin `javac`. Flutter usa JDK 21 ya configurado: `flutter config --jdk-dir /usr/lib/jvm/java-21-openjdk-amd64`.
- Plugin `flutter_tesseract_ocr 0.4.31`: su `build.gradle` usaba `jcenter()` (eliminado en Gradle 9). Ya está parcheado en `~/.pub-cache/hosted/pub.dev/flutter_tesseract_ocr-0.4.31/android/build.gradle` (backup en `build.gradle.bak`). Si se limpia el pub-cache, reaplicar el patch (quitar el bloque `buildscript { ... jcenter() ... }`).
- El plugin no expone confianza OCR ni metadatos; la confianza se estima por heurística.
- API real del plugin: `FlutterTesseractOcr.extractText(path, language: 'spa+eng', args: {'psm': '3'})`. Los docs del proyecto citan una API obsoleta (`FlutterTesseract.runOCROnImage`), no usarla.
- El plugin incluye ABI `x86_64` (emulador) y `arm64-v8a` (móvil físico).
- **Git/versionado (reglas de `docs/LEARNINGS.md`)**: todo push lleva su tag; `VERSION` (sin `v`) = último tag (con `v`); siguiente versión = tag + 0.0.1; conventional commits; ciclo patch 0-9. Actual: rama `feature/liquid-glass-ui`, tags `v1.0.0` y `v1.0.1`.

## Estética Liquid Glass (v1.0.1)

- Paleta (`lib/theme/app_theme.dart`): primary `#6C63FF`, secondary `#FF6584`, accent `#00D9FF`; dark `#0D0D2B`/`#1A1A3E`/`#252550`, light `#F5F5FF`/`#FFFFFF`/`#EEEEFF`.
- Widgets propios (sin dependencias nuevas): `GradientBackground` (DecoratedBox con `backgroundGradient(brightness)`), `GlassCard`/`GlassButton` (BackdropFilter + blur + gradientes translúcidos), `LiquidBar` (CustomPaint, senos animados), `ThemeTransitionOverlay` (reveal radial 700 ms), `ThemeController` (ChangeNotifier dark/light).
- `lib/main.dart`: `MultiProvider` añade `ThemeController` (primero de la lista).
- `lib/app/app.dart`: `MaterialApp` con `theme`/`darkTheme`/`themeMode`; en `builder` un `Stack` pone el `ThemeTransitionOverlay` encima cuando `overlayVisible`. NO usar `home:` + ruta `'/'` (ErrorWidget); usar `initialRoute`.
- Toggle: `_ThemeToggleButton` en `main_menu_view.dart` (esquina superior derecha), `GestureDetector.onTapDown` guarda `globalPosition` y `onTap` llama `context.read<ThemeController>().toggle(pos)`.
- `ThemeController.toggle`: guarda el color de fondo del tema ACTUAL como `overlayColor`, cambia `mode` y pone `overlayVisible=true` (el overlay cubre con el color viejo y el agujero revela el tema nuevo).
- `export_skill/` es SOLO referencia de la app original; está excluido de `analysis_options.yaml` (`analyzer.exclude`) y de git (`.gitignore`).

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

Dispositivos: emulador `emulator-5554` (DicomEmulator, API 34, 1080x2400) y móvil Redmi `192.168.1.33:35959` (Android 16). Si el emulador murió: `nohup /home/optimus/Android/Sdk/emulator/emulator -avd DicomEmulator -no-snapshot-save > /tmp/opencode/emulator.log 2>&1 &`, esperar `getprop sys.boot_completed`.

Lanzar y verificar:

```bash
adb -s <device> shell am force-stop com.example.tesseract_flt
adb -s <device> shell am start -n com.example.tesseract_flt/.MainActivity
adb -s <device> shell dumpsys window | grep mCurrentFocus
```

## Verificar UI sin leer capturas (debug)

El modelo no lee imágenes. Dos técnicas:

1. **VM service de Dart** (árbol de widgets):
   ```bash
   VM=$(adb -s emulator-5554 logcat -d | grep -oE "http://127.0.0.1:[0-9]+/[A-Za-z0-9_=]+/" | tail -1)
   PORT=$(echo "$VM" | grep -oE ':[0-9]+/' | tr -d ':/'); TOKEN=$(echo "$VM" | sed 's|.*:[0-9]*/||;s|/$||')
   adb -s emulator-5554 forward tcp:$PORT tcp:$PORT
   ISOLATE=$(curl -s "http://127.0.0.1:$PORT/$TOKEN/getVM" | python3 -c "import sys,json;d=json.load(sys.stdin);print([i['id'] for i in d['result']['isolates'] if i['name']=='main'][0])")
   curl -s "http://127.0.0.1:$PORT/$TOKEN/ext.flutter.debugDumpApp?isolateId=$ISOLATE"
   # geometría: ext.flutter.debugDumpRenderTree (JSON: result.data, decodificar con python json)
   ```
   Si el isolate aparece "Collected" o la respuesta es vacía, releer el VM service más reciente del logcat (la app se relanzó).
   El `debugDumpRenderTree` devuelve JSON con `result.data` escapado: `curl ... | python3 -c 'import sys,json;print(json.load(sys.stdin)["result"]["data"])'`.

2. **Muestreo de píxeles** (`adb exec-out screencap -p` + script Python que decodifica PNG): sirve para confirmar tema (light bg ≈ (245,245,255), dark bg ≈ (13,13,43)) y localizar botones (el gradiente primary ≈ #6C63FF). Script en `/tmp/opencode/` (recrear si falta: decodificar PNG RGBA con zlib, aplicar filtros 1-4).

## Taps/coordenadas en pantalla

- `adb shell input tap X Y` envía coordenadas FÍSICAS que incluyen la barra de estado → siempre calcular la posición en píxeles reales. En el emulador la status bar mide 128 px (SafeArea top ≈ 48.8 logical).
- **`input tap` rápido a veces NO dispara el GestureDetector** (down+up instantáneo). Usar `adb shell input swipe X Y X Y 120` (tap con hold) — confiable.
- El botón de tema del menú quedó en la esquina superior derecha: ≈ (992, 205) en el emulador. Botones del menú: "Camara" ≈ (472, 1026), "Galeria" ≈ (472, 1214).
- Obtener posiciones exactas con `debugDumpRenderTree`: buscar el `parentData: offset=...` del RenderBox y acumular offsets desde el Stack (top = SafeArea).

## Probar OCR vía galería

1. Preparar imagen con texto y `adb push img.png /sdcard/Pictures/`.
2. `adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Pictures/img.png`.
3. Tocar "Galeria" (≈ 472,1214 en emulador) — abre el photo picker del sistema; tocar la imagen.
4. La app corre OCR y navega a ResultView (verificar con debugDumpApp).
5. El picker puede ANR en emulador recién arrancado (media provider): `adb shell am force-stop com.android.providers.media.module` lo cierra y vuelve a la app.

## Icono del launcher

- Fuente: `assets/icon_launcher.svg` (gradiente #6C63FF→#FF6584 + "OCR" blanco + barra de escaneo #00D9FF→blanco). `icon_launcher_foreground.svg` para el adaptativo.
- Regenerar PNGs: `rsvg-convert -w 1024 -h 1024 assets/icon_launcher.svg -o assets/icon_launcher.png` (idem foreground).
- Aplicar: `dart run flutter_launcher_icons` (config en `pubspec.yaml`; `adaptive_icon_background: "#6C63FF"`).
- `assets/icon_launcher.png` debe estar en la lista `flutter.assets` del pubspec (se usa en el splash).

## Splash (la presentación)

`lib/views/splash_screen.dart`: `initialRoute: AppRoutes.splash`, duración 4 s. Fondo `GradientBackground` (light/dark). El icono (Image.asset del PNG) se agranda/achica desde el centro con `_pulseScale` (1.0→1.5→0.7→1.0 vía TweenSequence) durante 4 s y desciende 90 px durante los primeros 3 s (`dy = 90 * easeOutCubic * (t/0.75)`). Textos usan `AppTheme.textPrimary/textSecondary(context)`. Luego `Navigator.pushReplacementNamed(AppRoutes.mainMenu)`.

## Trampas conocidas

- `MaterialApp` NO debe tener `home:` y ruta `'/'` en `routes` a la vez → ErrorWidget (fondo rojo/letras amarillas). Usar `initialRoute`.
- `uiautomator dump` no muestra texto de Flutter (sin semántica); no usarlo para verificar Flutter.
- `Settings` de permisos de galería: `permission_handler` usa `READ_MEDIA_IMAGES` en Android 13+; se importa con prefijo `ph.` para no chocar con `ImagePicker`.
- Guardado de texto: intenta `/sdcard/Documents/tesseract`, fallback a `getApplicationDocumentsDirectory()`.
- **Stack con fit `loose` se encoge al contenido** → el `Positioned` se coloca mal. Usar `fit: StackFit.expand` en el Stack raíz del menú.
- El emulador con quickboot restaura snapshot: el tema (o cualquier estado en memoria) puede persistir al reiniciar; si parece "raro", `am force-stop` y relanzar.
- En el Redmi, el usuario puede estar usando otra app en primer plano: NO force-stopear apps ajenas ni interferir; verificar con `dumpsys window | grep mCurrentFocus` antes.
- `flutter analyze` analiza `export_skill/` (código de otra app) si no está excluido en `analysis_options.yaml`.

## Git/versionado (resumen)

```bash
git status; git branch --show-current; git log --oneline -3
# 1) VERSION = próximo (ej. 1.0.2) 2) git add -A 3) git commit -m "feat: ..."
# 4) git tag v1.0.2 5) git push origin feature/liquid-glass-ui --tags
```
Remote: `https://github.com/siliconvalleyar-oss/tesseract_flt.git`. Credenciales via credential helper store (`~/.git-credentials`); no dejar token en la URL del remote.
