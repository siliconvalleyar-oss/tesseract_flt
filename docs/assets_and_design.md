# Assets & Design Specification

[INICIO_ARCHIVO: assets_and_design.md]
# Assets & Design Specification - Flutter OCR App

## 1. LOGO DEL LAUNCHER

### 1.1 Especificaciones Obligatorias

**Nombre del archivo:** `logo.png` (preferido) o `logo.svg`

**Dimensiones:**
- Android: 512x512 px (Play Store), 192x192 px (adaptive), 48x48 px (legacy)
- iOS: 1024x1024 px (App Store), 180x180 px (iPhone), 167x167 px (iPad Pro)

**Formato:**
- PNG-24 con transparencia
- Fondo: Blanco puro (#FFFFFF)
- Estilo: Minimalista, flat design, sin gradientes ni sombras complejas

### 1.2 Conceptos de Diseno Sugeridos

**Opcion A (Recomendada - Minimalista):**
```
┌─────────────────────┐
│                     │
│    ┌───────────┐    │
│    │   OCR     │    │
│    │  [====]   │    │
│    └───────────┘    │
│                     │
└─────────────────────┘
```
- Cuadrado redondeado (radius: 24px)
- Texto "OCR" en sans-serif bold, color #2196F3
- Linea horizontal debajo simulando texto extraido
- Todo sobre fondo blanco

**Opcion B (Icono documento + lupa):**
- Documento con esquina doblada
- Lineas horizontales simples
- Lupa pequena en esquina inferior derecha
- Color: #2196F3 sobre fondo blanco

**Opcion C (Letra O como lente):**
- Letra "O" grande como lente circular
- Letras "CR" pequenas dentro de la "O"
- Estilo: flat, sin efectos

### 1.3 Restricciones

- Sin texto pequeno ilegible en tamanos reducidos
- Sin gradientes de color
- Sin sombras proyectadas
- Maximo 2 colores (mas blanco de fondo)
- Debe ser reconocible a 48x48 px
- Sin bordes complejos

---

## 2. ESTRUCTURA DE ASSETS

### 2.1 Organizacion de Carpetas

```
assets/
  ├── logo/
  │   ├── logo.png                   # Icono launcher (512x512)
  │   ├── logo_adaptive_foreground.png  # Capa foreground Android 8+
  │   ├── logo_adaptive_background.png  # Capa background (blanco)
  │   └── logo_ios.png               # Icono iOS (1024x1024)
  │
  ├── splash/
  │   ├── splash_logo.svg            # Logo estatico para splash
  │   ├── animated_logo.svg          # SVG con animaciones SMIL
  │   └── splash_background.png      # Fondo blanco del splash
  │
  ├── icons/
  │   ├── camera.png                 # Icono camara (opcional)
  │   ├── gallery.png                # Icono galeria (opcional)
  │   ├── copy.png                   # Icono copiar (opcional)
  │   ├── share.png                  # Icono compartir (opcional)
  │   └── save.png                   # Icono guardar (opcional)
  │
  └── images/
      └── placeholder.png            # Imagen placeholder (200x200)
```

### 2.2 Registro en pubspec.yaml

```yaml
flutter:
  assets:
    - assets/logo/logo.png
    - assets/logo/logo_adaptive_foreground.png
    - assets/logo/logo_adaptive_background.png
    - assets/logo/logo_ios.png
    - assets/splash/splash_logo.svg
    - assets/splash/animated_logo.svg
    - assets/splash/splash_background.png
    - assets/images/placeholder.png
```

---

## 3. SPLASH SCREEN ANIMADO

### 3.1 Concepto

Pantalla de inicio con animacion fluida que muestra el logo de forma animada
mientras se inicializa la app. Minimalista, sin elementos innecesarios.

**Caracteristicas:**
- Fondo blanco puro (#FFFFFF)
- Logo minimalista en el centro
- Animacion suave y profesional (3 segundos)
- Transicion hacia MainMenuView al completar
- Sin publicidad ni informacion innecesaria

### 3.2 Secuencia de Animacion

```
Tiempo  | Elemento              | Animacion
--------|-----------------------|----------------------------------
0-800ms | Fondo                 | Fade in (opacity 0 -> 1)
0-800ms | Logo SVG              | Scale 0.8 -> 1.0 + Fade in
800-2000ms | Linea de scan     | Movimiento vertical (centro -> borde)
2000-2800ms | Texto "OCR App"  | Fade in + slide desde abajo
2800-3200ms | Todos            | Fade out conjunto
3200ms  | Transicion            | Navegacion a MainMenuView
```

### 3.3 SVG Animado (animated_logo.svg)

```svg
<?xml version="1.0" encoding="UTF-8"?>
<svg width="200" height="200" viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="scanGradient" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" style="stop-color:#2196F3;stop-opacity:0" />
      <stop offset="50%" style="stop-color:#2196F3;stop-opacity:0.6" />
      <stop offset="100%" style="stop-color:#2196F3;stop-opacity:0" />
    </linearGradient>
  </defs>

  <!-- Fondo blanco -->
  <rect width="200" height="200" fill="#FFFFFF"/>

  <!-- Marco exterior redondeado -->
  <rect x="20" y="20" width="160" height="160" rx="24"
        fill="none" stroke="#2196F3" stroke-width="3"/>

  <!-- Linea de scan animada -->
  <rect x="30" y="30" width="140" height="4" rx="2" fill="url(#scanGradient)">
    <animate attributeName="y" values="30;150;30" dur="2s"
             repeatCount="indefinite"/>
    <animate attributeName="opacity" values="0;1;0" dur="2s"
             repeatCount="indefinite"/>
  </rect>

  <!-- Texto OCR con animacion de entrada -->
  <text x="100" y="115" text-anchor="middle"
        font-family="Arial, sans-serif" font-size="56"
        font-weight="bold" fill="#2196F3">
    OCR
    <animate attributeName="opacity" from="0" to="1"
             begin="0.5s" dur="0.5s" fill="freeze"/>
    <animateTransform attributeName="transform" type="translate"
                      values="0,20;0,0" begin="0.5s" dur="0.5s" fill="freeze"/>
  </text>

  <!-- Linea decorativa inferior -->
  <line x1="55" y1="135" x2="145" y2="135" stroke="#2196F3"
        stroke-width="3" stroke-linecap="round">
    <animate attributeName="x1" from="100" to="55" begin="0.8s" dur="0.4s" fill="freeze"/>
    <animate attributeName="x2" from="100" to="145" begin="0.8s" dur="0.4s" fill="freeze"/>
    <animate attributeName="opacity" from="0" to="1" begin="0.8s" dur="0.4s" fill="freeze"/>
  </line>
</svg>
```

### 3.4 Implementacion en Flutter

```dart
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeIn;
  late Animation<double> _scale;
  late Animation<double> _scanLine;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 3200),
      vsync: this,
    );

    _fadeIn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeIn),
      ),
    );

    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.25, curve: Curves.easeOutBack),
      ),
    );

    _scanLine = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 0.625, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 3200), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const MainMenuView(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFFFF),
      body: SafeArea(
        child: Center(
          child: FadeTransition(
            opacity: _fadeIn,
            child: ScaleTransition(
              scale: _scale,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/splash/splash_logo.svg',
                        width: 200,
                        height: 200,
                      ),
                      AnimatedBuilder(
                        animation: _scanLine,
                        builder: (context, child) {
                          final scanY = 100.0 - (80.0 * _scanLine.value);
                          return Positioned(
                            top: scanY,
                            left: 20,
                            right: 20,
                            child: Container(
                              height: 4,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.transparent,
                                    const Color(0xFF2196F3).withOpacity(0.6),
                                    Colors.transparent,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  FadeTransition(
                    opacity: _fadeIn,
                    child: const Text(
                      'OCR App',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2196F3),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

---

## 4. SYSTEM BAR, STATUS BAR Y NAVIGATION BAR

### 4.1 Reglas de Diseno

**OBLIGATORIO:** La interfaz NO debe superponerse a:
- Status Bar (barra de estado superior)
- Navigation Bar (barra de navegacion inferior en Android)
- System Gestures (gestos del sistema)

### 4.2 Utilidad de System UI

```dart
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class SystemUiHelper {
  static void configureStatusBar({
    required Brightness brightness,
    Color? statusBarColor,
    Color? statusBarIconBrightness,
  }) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: statusBarColor ?? Colors.transparent,
        statusBarIconBrightness: brightness,
        systemNavigationBarColor: statusBarColor ?? Colors.white,
        systemNavigationBarIconBrightness: brightness,
      ),
    );
  }

  static void setImmersiveMode() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
  }

  static EdgeInsets getSafeAreaPadding(BuildContext context) {
    return MediaQuery.of(context).padding;
  }

  static double getStatusBarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.top;
  }

  static double getNavigationBarHeight(BuildContext context) {
    return MediaQuery.of(context).padding.bottom;
  }
}
```

### 4.3 Uso en Vistas

```dart
class MainMenuView extends StatelessWidget {
  const MainMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    SystemUiHelper.configureStatusBar(
      brightness: Brightness.dark,
      statusBarColor: Colors.transparent,
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            top: SystemUiHelper.getStatusBarHeight(context),
            bottom: SystemUiHelper.getNavigationBarHeight(context),
          ),
          child: const Column(
            children: [
              // Contenido seguro
            ],
          ),
        ),
      ),
    );
  }
}
```

---

## 5. PALETA DE COLORES MINIMALISTA

### 5.1 Colores Principales

| Nombre | Hex | RGB | Uso |
|--------|-----|-----|-----|
| Primary | #2196F3 | 33, 150, 243 | Botones principales, acentos |
| Primary Dark | #1976D2 | 25, 118, 210 | Estados pressed |
| Secondary | #FF9800 | 255, 152, 0 | Botones secundarios (galeria) |
| Success | #4CAF50 | 76, 175, 80 | Confirmaciones |
| Error | #F44336 | 244, 67, 54 | Errores |
| Warning | #FFC107 | 255, 193, 7 | Advertencias |

### 5.2 Colores Neutros

| Nombre | Hex | RGB | Uso |
|--------|-----|-----|-----|
| Background | #FFFFFF | 255, 255, 255 | Fondo principal |
| Surface | #F5F5F5 | 245, 245, 245 | Cards, dialogs |
| Surface Variant | #EEEEEE | 238, 238, 238 | Bordes, divisores |
| On Surface | #212121 | 33, 33, 33 | Texto principal |
| On Surface Variant | #757575 | 117, 117, 117 | Texto secundario |
| Outline | #BDBDBD | 189, 189, 189 | Bordes de inputs |

### 5.3 Variables en Codigo

```dart
class AppColors {
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color secondary = Color(0xFFFF9800);
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFF44336);
  static const Color warning = Color(0xFFFFC107);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color onSurface = Color(0xFF212121);
  static const Color onSurfaceVariant = Color(0xFF757575);
  static const Color outline = Color(0xFFBDBDBD);
}
```

---

## 6. TIPOGRAFIA MINIMALISTA

### 6.1 Familias Tipograficas

**Principal:** Roboto (incluida en Flutter)
**Alternativa:** Montserrat (opcional, para titulos)

### 6.2 Escala Tipografica

| Nombre | Tamano | Peso | Uso |
|--------|--------|------|-----|
| displayLarge | 32sp | 600 | Titulo principal |
| headlineMedium | 24sp | 600 | Titulos de seccion |
| titleLarge | 20sp | 500 | Titulos de cards |
| bodyLarge | 16sp | 400 | Texto principal |
| bodyMedium | 14sp | 400 | Texto secundario |
| labelLarge | 14sp | 500 | Botones |
| labelMedium | 12sp | 500 | Labels pequenos |
| bodySmall | 12sp | 400 | Hints, texto auxiliar |

---

## 7. ESPACIADO Y LAYOUT

### 7.1 Sistema de Espaciado (8pt grid)

| Token | Valor | Uso |
|-------|-------|-----|
| xs | 4.0 | Espaciado minimo |
| sm | 8.0 | Entre elementos relacionados |
| md | 16.0 | Espaciado estandar |
| lg | 24.0 | Entre secciones |
| xl | 32.0 | Espaciado generoso |
| xxl | 48.0 | Entre bloques grandes |

### 7.2 Reglas de Layout

- Todos los padding usan valores multiplos de 8
- Margenes entre widgets: 16px estandar
- Espaciado entre secciones: 24px
- Padding lateral en pantallas: 16px (mobile), 24px (tablet)

---

## 8. COMPONENTES DE UI

### 8.1 Botones

```dart
// Boton Primario
ElevatedButton(
  onPressed: _onPressed,
  style: ElevatedButton.styleFrom(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    elevation: 0,
  ),
  child: const Text('Capturar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
)

// Boton Secundario
OutlinedButton(
  onPressed: _onPressed,
  style: OutlinedButton.styleFrom(
    foregroundColor: AppColors.primary,
    side: const BorderSide(color: AppColors.primary, width: 1.5),
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  child: const Text('Galeria'),
)
```

### 8.2 Cards

```dart
Card(
  elevation: 0,
  color: AppColors.surface,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
    side: const BorderSide(color: AppColors.outline, width: 1),
  ),
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Contenido
      ],
    ),
  ),
)
```

---

## 9. ICONOS

### 9.1 Biblioteca Principal

Material Icons (incluido en Flutter)

### 9.2 Iconos Utilizados

| Accion | Icono | Codigo | Tamano |
|--------|-------|--------|--------|
| Camara | Camera | `Icons.camera_alt` | 28x28 |
| Galeria | Photo Library | `Icons.photo_library` | 28x28 |
| Copiar | Copy | `Icons.copy` | 24x24 |
| Compartir | Share | `Icons.share` | 24x24 |
| Guardar | Save | `Icons.save` | 24x24 |
| Cerrar | Close | `Icons.close` | 24x24 |
| Check | Check Circle | `Icons.check_circle` | 24x24 |
| Error | Error | `Icons.error_outline` | 24x24 |

---

## 10. LAYOUT LANDSCAPE

### 10.1 Reglas de Adaptacion

**OBLIGATORIO:** La app debe funcionar correctamente en modo landscape sin
errores de superposicion o calculo incorrecto.

### 10.2 Implementacion

```dart
class ResponsiveLayout extends StatelessWidget {
  final Widget portrait;
  final Widget landscape;

  const ResponsiveLayout({
    super.key,
    required this.portrait,
    required this.landscape,
  });

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;

    if (orientation == Orientation.landscape) {
      return landscape;
    }
    return portrait;
  }
}
```

### 10.3 Main Menu en Landscape

```dart
class MainMenuView extends StatelessWidget {
  const MainMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ResponsiveLayout(
          portrait: _buildPortraitLayout(context),
          landscape: _buildLandscapeLayout(context),
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/logo/logo.png', width: 120, height: 120),
          const SizedBox(height: 48),
          const Text('OCR App', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Text('Extrae texto de imagenes', style: TextStyle(color: AppColors.onSurfaceVariant)),
          const SizedBox(height: 64),
          _buildButtons(context),
        ],
      ),
    );
  }

  Widget _buildLandscapeLayout(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/logo/logo.png', width: 100, height: 100),
          const SizedBox(width: 48),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('OCR App', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Extrae texto de imagenes', style: TextStyle(color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 32),
                _buildButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () => _openCamera(context),
          icon: const Icon(Icons.camera_alt, size: 24),
          label: const Text('Camara'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => _openGallery(context),
          icon: Icon(Icons.photo_library, size: 24, color: AppColors.primary),
          label: Text('Galeria', style: TextStyle(color: AppColors.primary)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            side: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ],
    );
  }
}
```

### 10.4 Reglas para Landscape

- Usar `OrientationBuilder` o `MediaQuery.orientation` para detectar orientacion
- Usar `Flexible` y `Expanded` para distribuir espacio
- No usar tamanos fijos que puedan causar overflow
- Probar en tamanos de pantalla pequenos (320x568 en landscape)
- Usar `SafeArea` para evitar system bars
- Considerar teclado en landscape (puede cubrir contenido)

---

## 11. FUNCIONALIDADES ESPECIFICAS

### 11.1 Acceso a Galeria

```dart
class GalleryView extends StatefulWidget {
  const GalleryView({super.key});

  @override
  State<GalleryView> createState() => _GalleryViewState();
}

class _GalleryViewState extends State<GalleryView> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final hasPermission = await PermissionsHelper.requestGalleryPermission();
    if (!hasPermission) {
      _showPermissionDeniedDialog();
      return;
    }

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 85,
    );

    if (image == null) return;
    _processOcr(image.path);
  }

  Future<void> _processOcr(String imagePath) async {
    setState(() => _isProcessing = true);

    try {
      final ocrController = context.read<OcrController>();
      await ocrController.processImage(imagePath);

      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ResultView()),
      );
    } catch (e) {
      _showErrorDialog(e.toString());
    } finally {
      setState(() => _isProcessing = false);
    }
  }
}
```

### 11.2 Copiar Texto al Portapapeles

```dart
Future<void> _copyTextToClipboard(String text) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Texto copiado al portapapeles'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  } catch (e) {
    _showErrorDialog('Error al copiar texto');
  }
}
```

### 11.3 Compartir Texto

```dart
import 'package:share_plus/share_plus.dart';

Future<void> _shareText(String text) async {
  try {
    await Share.share(
      text,
      subject: 'Texto extraido con OCR App',
    );
  } catch (e) {
    _showErrorDialog('Error al compartir texto');
  }
}
```

### 11.4 Guardar en /sdcard/Documents/tesseract/

```dart
import 'dart:io';
import 'package:path_provider/path_provider.dart';

Future<void> _saveTextToFile(String text) async {
  try {
    // Ruta directa a /sdcard/Documents/tesseract/
    final String sdcardPath = '/sdcard/Documents/tesseract';
    final Directory tesseractDir = Directory(sdcardPath);

    // Crear directorio si no existe
    if (!await tesseractDir.exists()) {
      await tesseractDir.create(recursive: true);
    }

    // Construir nombre: tesseract(fecha_hora_min).txt
    final String timestamp = DateTime.now().toIso8601String()
        .replaceAll(RegExp(r'[:.]'), '_')
        .replaceAll('-', '')
        .substring(0, 12); // YYYYMMDD_HHMM

    final String fileName = 'tesseract($timestamp).txt';
    final String fullPath = '$sdcardPath/$fileName';

    // Crear archivo
    final File file = File(fullPath);
    await file.writeAsString(text);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Guardado en: $fullPath'),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  } catch (e) {
    _showErrorDialog('Error al guardar archivo: $e');
  }
}
```

### 11.5 Formato del Nombre de Archivo

**Patron:** `tesseract(fecha_hora_min).txt`

**Ejemplo:**
```
tesseract(20260730_1945).txt
```

**Formato detallado:**
```
tesseract = prefijo
( = apertura
2026 = anio (4 digitos)
07 = mes (2 digitos)
30 = dia (2 digitos)
_ = separador
19 = hora (2 digitos, 24h)
45 = minuto (2 digitos)
) = cierre
.txt = extension
```

**Ruta completa:**
```
/sdcard/Documents/tesseract/tesseract(20260730_1945).txt
```

---

## 12. COMPARTIR A MULTIPLES APPS

### 12.1 Apps Soportadas

La funcionalidad de compartir debe soportar:

- WhatsApp
- Telegram
- Gmail / Mail
- Google Drive
- Google Keep
- ChatGPT (via share sheet)
- Copilot
- Gemini
- Notas
- Otras apps que reciban texto plano

### 12.2 Implementacion

```dart
import 'package:share_plus/share_plus.dart';

Future<void> _shareText(String text) async {
  try {
    // Compartir texto plano
    await Share.share(
      text,
      subject: 'Texto extraido con OCR App',
    );

    // Alternativa: compartir como archivo de texto
    // final file = File(path);
    // await Share.shareXFiles([XFile(file.path)], text: 'Texto extraido');
  } catch (e) {
    _showErrorDialog('Error al compartir texto');
  }
}
```

### 12.3 Menu de Compartir en ResultView

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [
    IconButton(
      onPressed: () => _copyTextToClipboard(_result.text),
      icon: const Icon(Icons.copy, size: 24),
      color: AppColors.primary,
      tooltip: 'Copiar',
    ),
    IconButton(
      onPressed: () => _shareText(_result.text),
      icon: const Icon(Icons.share, size: 24),
      color: AppColors.primary,
      tooltip: 'Compartir',
    ),
    IconButton(
      onPressed: () => _saveTextToFile(_result.text),
      icon: const Icon(Icons.save, size: 24),
      color: AppColors.primary,
      tooltip: 'Guardar',
    ),
  ],
)
```

---

## 13. MINIMALISMO EN UI

### 13.1 Principios

1. **Sin decoraciones innecesarias:** Sin sombras, gradientes o bordes decorativos
2. **Espacio en blanco:** Usar generosamente para respirar
3. **Colores limitados:** Maximo 3 colores por pantalla
4. **Tipografia limpia:** Sin efectos de texto
5. **Iconografia simple:** Iconos de una linea, sin relleno complejo
6. **Transiciones sutiles:** Animaciones cortas y suaves
7. **Sin ruido visual:** Sin patrones de fondo ni texturas

### 13.2 Reglas de Estilo

| Elemento | Regla Minimalista |
|----------|------------------|
| Botones | Sin sombras, sin gradientes, bordes redondeados simples |
| Cards | Fondo blanco, borde sutil (1px), sin elevacion |
| Inputs | Borde simple, sin iconos decorativos |
| Iconos | Linea continua, sin relleno complejo |
| Colores | Maximo 2-3 colores por pantalla |
| Espaciado | Generoso, sin comprimir elementos |

---

## 14. CONFIGURACION NATIVA

### 14.1 Android: AndroidManifest.xml

```xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" android:maxSdkVersion="28" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.INTERNET" />

    <application
        android:label="OCR App"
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

</manifest>
```

### 14.2 iOS: Info.plist

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>$(DEVELOPMENT_LANGUAGE)</string>
    <key>CFBundleDisplayName</key>
    <string>OCR App</string>
    <key>CFBundleExecutable</key>
    <string>$(EXECUTABLE_NAME)</string>
    <key>CFBundleIdentifier</key>
    <string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>OCR App</string>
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
        <string>UIInterfaceOrientationLandscapeLeft</string>
        <string>UIInterfaceOrientationLandscapeRight</string>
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

---

## 15. CHECKLIST DE IMPLEMENTACION

### Diseno

- [ ] Diseno del logo aprobado (minimalista, fondo blanco)
- [ ] Logo exportado en PNG 512x512 y 1024x1024
- [ ] Logo exportado en SVG (opcional)
- [ ] Animacion del splash screen definida
- [ ] Paleta de colores definida
- [ ] Tipografia seleccionada
- [ ] Iconos de la app definidos

### Assets

- [ ] `assets/logo/logo.png` creado
- [ ] `assets/splash/splash_logo.svg` creado
- [ ] `assets/splash/animated_logo.svg` creado
- [ ] `assets/images/placeholder.png` creado
- [ ] Assets declarados en pubspec.yaml

### Implementacion

- [ ] Splash screen implementado en Flutter
- [ ] Animaciones del splash funcionando
- [ ] Status bar configurada correctamente
- [ ] Navigation bar respetada (SafeArea)
- [ ] Sin superposicion de UI sobre system bars
- [ ] Layout portrait implementado
- [ ] Layout landscape implementado
- [ ] Responsive a todos los tamanos de pantalla

### Funcionalidad

- [ ] Galeria accesible desde MainMenuView
- [ ] Permiso de galeria solicitado
- [ ] OCR procesa imagen desde galeria
- [ ] Boton copiar funcional
- [ ] Boton compartir funcional (WhatsApp, Mail, ChatGPT, Copilot, Gemini)
- [ ] Boton guardar funcional
- [ ] Archivos guardados en /sdcard/Documents/tesseract/tesseract(fecha_hora_min).txt
- [ ] Formato de nombre correcto

### Testing

- [ ] Probar en dispositivo Android (portrait)
- [ ] Probar en dispositivo Android (landscape)
- [ ] Probar en iPhone (portrait)
- [ ] Probar en iPhone (landscape)
- [ ] Probar en tablet (ambas orientaciones)
- [ ] Verificar que no hay errores de overflow
- [ ] Verificar que no hay superposicion de system bars
- [ ] Verificar que el splash se ve correctamente
- [ ] Verificar que el logo se ve en tamanos pequenos

---
[FIN_ARCHIVO: assets_and_design.md]
---
