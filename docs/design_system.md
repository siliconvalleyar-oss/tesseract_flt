# Design System - Flutter OCR App

[INICIO_ARCHIVO: design_system.md]
# Design System - Flutter OCR App

## 1. IDENTIDAD VISUAL

### 1.1 Logo del Launcher

**Nombre del archivo:** `logo.png` (o `logo.svg`)

**Especificaciones:**
- Formato: PNG (con transparencia) o SVG
- Fondo: Blanco puro (#FFFFFF)
- Estilo: Minimalista
- Dimensiones: 512x512 px (para Play Store) y 1024x1024 px (para App Store)
- Peso del archivo: Menor a 100KB

**Concepto sugerido:**
El logo debe representar el concepto de "extraccion de texto desde imagenes".
Sugerencias de diseno:

1. **Opcion A (Minimalista geometrico):**
   - Un cuadrado con bordes redondeados
   - Dentro, las letras "OCR" en tipografia sans-serif bold
   - Color de las letras: Azul #2196F3
   - Sin sombras ni efectos complejos

2. **Opcion B (Icono de documento + lupa):**
   - Un documento (rectangulo con esquina doblada)
   - Una lupa pequena superpuesta
   - Lineas de texto dentro del documento
   - Todo en azul #2196F3 sobre fondo blanco

3. **Opcion C (Letra "O" estilizada):**
   - La letra "O" como lente de camara
   - Dentro de la "O", las letras "CR" en pequeno
   - Estilo flat, sin gradientes

**Recomendacion:** Opcion A por su simplicidad y legibilidad en tamanos pequenos.

### 1.2 Splash Screen (Pantalla de Inicio)

**Nombre del archivo:** `splash.svg` (recomendado) o animacion programada

**Tipo:** SVG animado con efectos de movimiento

**Concepto sugerido:**
El splash screen debe transmitir los valores de la app: rapidez, precision, simplicidad.

**Animacion recomendada:**

```
Fase 1 (0-500ms): Fade in del logo
  - El logo aparece gradualmente desde opacidad 0 a 1
  - Escala de 0.9 a 1.0

Fase 2 (500-1500ms): Animacion del icono
  - Opcion A: El icono de camara hace un "scan" de arriba a abajo
    (linea de luz que recorre el icono de arriba a abajo)
  - Opcion B: Las letras "OCR" se escriben progresivamente
  - Opcion C: Un circulo se expande desde el centro (efecto radar)

Fase 3 (1500-2500ms): Fade out y transicion
  - El logo se desvanece
  - Aparece el nombre de la app "OCR App" debajo del logo
  - Transicion suave hacia la pantalla principal
```

**Implementacion tecnica:**

Usar `flutter_native_splash` para la pantalla estatica y una animacion
programada en Flutter para la fase dinamica.

```yaml
# pubspec.yaml - Anadir dependencia
dependencies:
  flutter_native_splash: ^2.4.0
```

```dart
// lib/widgets/splash_screen.dart
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeIn)),
    );

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.3, curve: Curves.easeOut)),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainMenuView()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo animado
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(200, 200),
                      painter: LogoPainter(_controller.value),
                    );
                  },
                ),
                const SizedBox(height: 32),
                // Nombre de la app
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF2196F3),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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

class LogoPainter extends CustomPainter {
  final double animationValue;

  LogoPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2196F3)
      ..style = PaintingStyle.fill;

    // Dibujar cuadrado redondeado (fondo blanco)
    final bgPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      const Radius.circular(24),
    );
    canvas.drawRRect(rect, bgPaint);

    // Dibujar letra O (como lente de camara)
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.35;
    final innerRadius = size.width * 0.25;

    // Efecto de escaneo (linea que se mueve de arriba a abajo)
    final scanY = size.height * 0.5 - (size.height * 0.4 * animationValue);
    final scanPaint = Paint()
      ..color = const Color(0xFF2196F3).withOpacity(0.3)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(0, scanY - 2, size.width, 4),
      scanPaint,
    );

    // Dibujar letras OCR
    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'OCR',
        style: TextStyle(
          color: Color(0xFF2196F3),
          fontSize: 48,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) => true;
}
```

**Archivos necesarios:**

```
assets/
  ├── logo/
  │   ├── logo.png              # Icono del launcher (512x512)
  │   ├── logo_adaptive.png     # Icono adaptativo Android
  │   └── logo_foreground.png   # Capa foreground para icono adaptativo
  ├── splash/
  │   ├── splash.svg            # Splash screen estatico
  │   └── animated_logo.svg     # Logo animado para splash
  └── images/
      └── placeholder.png       # Imagen placeholder
```

---

## 2. PALETA DE COLORES

### 2.1 Colores Principales

| Nombre | Hex | RGB | Uso |
|--------|-----|-----|-----|
| Primary | #2196F3 | 33, 150, 243 | Botones principales, acentos, links |
| Primary Dark | #1976D2 | 25, 118, 210 | Estados pressed, hover |
| Primary Light | #BBDEFB | 187, 222, 251 | Fondos de botones deshabilitados |
| Secondary | #FF9800 | 255, 152, 0 | Botones secundarios, iconos de accion |
| Secondary Dark | #F57C00 | 245, 124, 0 | Estados pressed |
| Accent | #4CAF50 | 76, 175, 80 | Mensajes de exito, confirmaciones |

### 2.2 Colores de Estado

| Nombre | Hex | Uso |
|--------|-----|-----|
| Success | #4CAF50 | Operaciones exitosas |
| Error | #F44336 | Errores, alertas |
| Warning | #FF9800 | Advertencias |
| Info | #2196F3 | Informacion general |

### 2.3 Colores de Fondo y Superficie

| Nombre | Hex | Uso |
|--------|-----|-----|
| Background | #FFFFFF | Fondo principal de pantallas |
| Surface | #F5F5F5 | Fondo de cards, dialogs |
| Surface Variant | #EEEEEE | Bordes, divisores |
| On Surface | #212121 | Texto principal |
| On Surface Variant | #757575 | Texto secundario |

### 2.4 Uso en Codigo

```dart
// lib/theme/app_theme.dart
class AppTheme {
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryDark = Color(0xFF1976D2);
  static const Color secondary = Color(0xFFFF9800);
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF5F5F5);
  static const Color error = Color(0xFFF44336);
  static const Color success = Color(0xFF4CAF50);

  static ThemeData get lightTheme {
    return ThemeData(
      primarySwatch: Colors.blue,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.light(
        primary: primary,
        secondary: secondary,
        error: error,
        surface: surface,
      ),
      useMaterial3: true,
    );
  }
}
```

---

## 3. TIPOGRAFIA

### 3.1 Familias Tipograficas

**Fuente principal:** Roboto (incluida en Flutter por defecto)

**Fuente alternativa (opcional):** Montserrat para titulos

```yaml
# pubspec.yaml - Agregar fuente personalizada (opcional)
flutter:
  fonts:
    - family: Montserrat
      fonts:
        - asset: assets/fonts/Montserrat-Regular.ttf
        - asset: assets/fonts/Montserrat-Bold.ttf
          weight: 700
```

### 3.2 Escala Tipografica

| Nombre | Tamano | Peso | Uso |
|--------|--------|------|-----|
| displayLarge | 57sp | 400 | Textos muy grandes (opcional) |
| displayMedium | 45sp | 400 | Titulos principales |
| headlineLarge | 32sp | 400 | Titulos de pantalla |
| headlineMedium | 28sp | 400 | Subtitulos importantes |
| titleLarge | 22sp | 500 | Titulos de seccion |
| titleMedium | 16sp | 500 | Titulos de cards |
| bodyLarge | 16sp | 400 | Texto principal |
| bodyMedium | 14sp | 400 | Texto secundario |
| bodySmall | 12sp | 400 | Texto auxiliar, hints |
| labelLarge | 14sp | 500 | Botones |
| labelMedium | 12sp | 500 | Labels pequenos |

### 3.3 Uso en Codigo

```dart
Text(
  'Titulo Principal',
  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
    color: const Color(0xFF212121),
    fontWeight: FontWeight.w600,
  ),
)

Text(
  'Texto secundario',
  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
    color: const Color(0xFF757575),
  ),
)
```

---

## 4. ESPACIADO Y LAYOUT

### 4.1 Sistema de Espaciado

| Token | Valor | Uso |
|-------|-------|-----|
| space_xxs | 4.0 | Espaciado minimo entre elementos |
| space_xs | 8.0 | Espaciado entre elementos relacionados |
| space_sm | 12.0 | Espaciado en listas compactas |
| space_md | 16.0 | Espaciado estandar |
| space_lg | 24.0 | Espaciado entre secciones |
| space_xl | 32.0 | Espaciado generoso |
| space_xxl | 48.0 | Espaciado entre bloques grandes |

### 4.2 Margenes y Padding

```dart
// Padding estandar
EdgeInsets.all(16.0)  // Padding general
EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0)
EdgeInsets.only(left: 16.0, top: 8.0, right: 16.0, bottom: 8.0)

// Margenes estandar
SizedBox(height: 16.0)  // Espacio vertical
SizedBox(width: 16.0)   // Espacio horizontal
```

### 4.3 Dimensiones de Componentes

| Componente | Ancho | Alto | Radio |
|------------|-------|------|-------|
| Boton estandar | 200.0 | 48.0 | 8.0 |
| Boton icono | 48.0 | 48.0 | 24.0 |
| TextField | double.infinity | 56.0 | 8.0 |
| Card | double.infinity | Auto | 12.0 |
| Dialog | 320.0 | Auto | 16.0 |
| Bottom Sheet | double.infinity | Auto | 16.0 |

---

## 5. COMPONENTES DE UI

### 5.1 Botones

#### Boton Primario

```dart
ElevatedButton(
  onPressed: () {},
  style: ElevatedButton.styleFrom(
    backgroundColor: const Color(0xFF2196F3),
    foregroundColor: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8.0),
    ),
  ),
  child: const Text('Boton Primario'),
)
```

#### Boton Secundario

```dart
OutlinedButton(
  onPressed: () {},
  style: OutlinedButton.styleFrom(
    foregroundColor: const Color(0xFF2196F3),
    side: const BorderSide(color: Color(0xFF2196F3)),
    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8.0),
    ),
  ),
  child: const Text('Boton Secundario'),
)
```

#### Boton de Texto

```dart
TextButton(
  onPressed: () {},
  child: const Text(
    'Boton de Texto',
    style: TextStyle(color: Color(0xFF2196F3)),
  ),
)
```

#### Boton Icono (FloatingActionButton)

```dart
FloatingActionButton(
  onPressed: () {},
  backgroundColor: const Color(0xFF2196F3),
  child: const Icon(Icons.camera_alt, color: Colors.white),
)
```

### 5.2 Tarjetas (Cards)

```dart
Card(
  elevation: 2.0,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12.0),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Titulo de Card',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8.0),
        Text(
          'Contenido de la card',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    ),
  ),
)
```

### 5.3 Campos de Texto (TextField)

```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Ingrese texto',
    hintText: 'Texto de ejemplo',
    prefixIcon: const Icon(Icons.text_fields),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: const BorderSide(color: Color(0xFF2196F3), width: 2.0),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: const BorderSide(color: Color(0xFFF44336), width: 2.0),
    ),
  ),
)
```

### 5.4 SnackBar (Mensajes)

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: const Text('Mensaje de confirmacion'),
    backgroundColor: const Color(0xFF323232),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8.0),
    ),
    action: SnackBarAction(
      label: 'DESHACER',
      textColor: const Color(0xFF2196F3),
      onPressed: () {},
    ),
  ),
);
```

---

## 6. ICONOS

### 6.1 Biblioteca de Iconos

Se utiliza Material Icons (incluido en Flutter) como biblioteca principal.

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
```

### 6.2 Iconos Utilizados

| Icono | Codigo | Uso |
|-------|--------|-----|
| Camara | `Icons.camera_alt` | Boton de captura |
| Galeria | `Icons.photo_library` | Boton de galeria |
| Copiar | `Icons.copy` | Boton de copiar texto |
| Guardar | `Icons.save` | Boton de guardar archivo |
| Nueva Imagen | `Icons.camera_alt` | Boton de nueva captura |
| Cancelar | `Icons.close` | Boton de cancelar |
| Check | `Icons.check_circle` | Mensajes de exito |
| Error | `Icons.error` | Mensajes de error |
| Info | `Icons.info` | Mensajes informativos |
| Cargando | `Icons.hourglass_empty` | Indicador de carga |
| Menu | `Icons.menu` | Menu hamburguesa (opcional) |
| Ajustes | `Icons.settings` | Pantalla de configuracion (opcional) |
| Ayuda | `Icons.help_outline` | Pantalla de ayuda (opcional) |

### 6.3 Tamano de Iconos

| Contexto | Tamano | Color |
|----------|--------|-------|
| Botones grandes | 24.0 | Blanco o Primary |
| Botones pequenos | 20.0 | Blanco o Primary |
| Iconos de lista | 24.0 | On Surface |
| Iconos de accion | 20.0 | Primary |
| Iconos de FAB | 24.0 | Blanco |

---

## 7. ANIMACIONES

### 7.1 Animaciones del Splash Screen

El splash screen debe tener la siguiente secuencia:

```
Tiempo  | Elemento              | Animacion
--------|-----------------------|----------------------------------
0-500ms | Fondo                 | Fade in (opacidad 0 -> 1)
0-500ms | Logo                  | Scale 0.9 -> 1.0 + Fade in
500-1500ms | Linea de scan     | Movimiento vertical (arriba -> abajo)
1500-2000ms | Texto "OCR App"  | Fade in + slide up
2000-2500ms | Todos            | Fade out y transicion
```

### 7.2 Animaciones de Transicion

```dart
// Transicion entre pantallas
PageRouteBuilder(
  pageBuilder: (context, animation, secondaryAnimation) => const ResultView(),
  transitionsBuilder: (context, animation, secondaryAnimation, child) {
    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    const curve = Curves.easeInOut;

    var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
    var offsetAnimation = animation.drive(tween);

    return SlideTransition(
      position: offsetAnimation,
      child: child,
    );
  },
)
```

### 7.3 Animaciones de Carga

```dart
// Indicador de carga personalizado
class LoadingIndicator extends StatefulWidget {
  const LoadingIndicator({super.key});

  @override
  State<LoadingIndicator> createState() => _LoadingIndicatorState();
}

class _LoadingIndicatorState extends State<LoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(_controller);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value * 2 * pi,
          child: const Icon(
            Icons.hourglass_empty,
            size: 48.0,
            color: Color(0xFF2196F3),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 7.4 Animaciones de Botones

```dart
// Efecto ripple en botones
InkWell(
  onTap: () {},
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
    decoration: BoxDecoration(
      color: const Color(0xFF2196F3),
      borderRadius: BorderRadius.circular(8.0),
    ),
    child: const Text('Boton', style: TextStyle(color: Colors.white)),
  ),
)
```

---

## 8. ESTADOS Y COMPORTAMIENTO

### 8.1 Estados de Botones

| Estado | Color de Fondo | Color de Texto | Opacidad |
|--------|---------------|----------------|----------|
| Normal | #2196F3 | #FFFFFF | 1.0 |
| Hover | #1976D2 | #FFFFFF | 1.0 |
| Pressed | #0D47A1 | #FFFFFF | 0.8 |
| Disabled | #BBDEFB | #FFFFFF | 0.5 |
| Loading | #2196F3 | #FFFFFF | 1.0 (con indicador) |

### 8.2 Estados de TextField

| Estado | Borde | Label |
|--------|-------|-------|
| Normal | #BDBDBD | #757575 |
| Focused | #2196F3 (2px) | #2196F3 |
| Error | #F44336 (2px) | #F44336 |
| Disabled | #E0E0E0 | #BDBDBD |

---

## 9. RESPONSIVE DESIGN

### 9.1 Breakpoints

| Dispositivo | Ancho Min | Ancho Max | Layout |
|-------------|-----------|-----------|--------|
| Mobile Small | 320px | 399px | Compacto |
| Mobile | 400px | 599px | Estandar |
| Tablet | 600px | 839px | Expandido |
| Tablet Large | 840px | 1199px | Amplio |
| Desktop | 1200px | - | Full |

### 9.2 Adaptacion de Componentes

```dart
// Ajustar tamano de fuente segun dispositivo
double responsiveFontSize(BuildContext context, double baseSize) {
  final width = MediaQuery.of(context).size.width;
  if (width < 400) return baseSize * 0.9;
  if (width > 840) return baseSize * 1.1;
  return baseSize;
}

// Ajustar padding segun dispositivo
EdgeInsets responsivePadding(BuildContext context) {
  final width = MediaQuery.of(context).size.width;
  if (width < 400) return const EdgeInsets.all(12.0);
  if (width > 840) return const EdgeInsets.all(24.0);
  return const EdgeInsets.all(16.0);
}
```

---

## 10. TEMAS

### 10.1 Tema Claro (Default)

```dart
static ThemeData get lightTheme {
  return ThemeData(
    primarySwatch: Colors.blue,
    primaryColor: const Color(0xFF2196F3),
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    colorScheme: ColorScheme.light(
      primary: const Color(0xFF2196F3),
      secondary: const Color(0xFFFF9800),
      error: const Color(0xFFF44336),
      surface: const Color(0xFFF5F5F5),
      onSurface: const Color(0xFF212121),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontSize: 32.sp,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF212121),
      ),
      bodyMedium: TextStyle(
        fontSize: 14.sp,
        color: const Color(0xFF212121),
      ),
    ),
    useMaterial3: true,
  );
}
```

### 10.2 Tema Oscuro (Opcional)

```dart
static ThemeData get darkTheme {
  return ThemeData(
    primarySwatch: Colors.blue,
    primaryColor: const Color(0xFF2196F3),
    scaffoldBackgroundColor: const Color(0xFF121212),
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF2196F3),
      secondary: const Color(0xFFFF9800),
      error: const Color(0xFFF44336),
      surface: const Color(0xFF1E1E1E),
      onSurface: const Color(0xFFE0E0E0),
    ),
    useMaterial3: true,
  );
}
```

---

## 11. ACCESIBILIDAD

### 11.1 Contraste

- Todos los textos deben tener contraste minimo de 4.5:1 (WCAG AA).
- Textos grandes (18px+) deben tener contraste minimo de 3:1.

### 11.2 Tamano de Touch

- Todos los elementos interactivos deben tener al menos 48x48 px.
- Espaciado entre elementos tactiles: minimo 8px.

### 11.3 Soporte de Lectores de Pantalla

```dart
Semantics(
  label: 'Boton de captura de camara',
  hint: 'Presione para capturar una foto',
  button: true,
  child: FloatingActionButton(
    onPressed: _captureImage,
    child: const Icon(Icons.camera_alt),
  ),
)
```

### 11.4 Soporte de Zoom

```dart
MediaQuery(
  data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
  child: const MyApp(),
)
```

---

## 12. PAUTAS DE DISENO

### 12.1 Principios

1. **Minimalismo:** Usar elementos visuales solo cuando sea necesario.
2. **Consistencia:** Mantener el mismo estilo en toda la app.
3. **Claridad:** Los elementos deben ser faciles de entender.
4. **Eficiencia:** Reducir pasos para realizar tareas comunes.
5. **Feedback:** Mostrar retroalimentacion visual en cada accion.

### 12.2 Uso de Sombras

```dart
BoxShadow(
  color: Colors.black.withOpacity(0.1),
  blurRadius: 8.0,
  offset: const Offset(0, 2),
)
```

### 12.3 Bordes Redondeados

| Elemento | Radio |
|----------|-------|
| Botones | 8.0 |
| Cards | 12.0 |
| Dialogs | 16.0 |
| TextField | 8.0 |
| Bottom Sheet | 16.0 |
| SnackBar | 8.0 |

### 12.4 Uso de Iconos vs Imagenes

- Preferir iconos矢量 (Material Icons) sobre imagenes rasterizadas.
- Usar imagenes solo para fotos de usuario o contenido generado.
- Mantener iconos en un solo color (onSurface o primary).

---

## 13. ASSETS REQUERIDOS

### 13.1 Estructura de Carpetas

```
assets/
  ├── logo/
  │   ├── logo.png                  # 512x512 px
  │   ├── logo_adaptive.png         # 108x108 dp (Android adaptive)
  │   └── logo_foreground.png       # Capa foreground (sin fondo)
  ├── splash/
  │   ├── splash.png                # Splash estatico (Android)
  │   ├── splash@2x.png             # Splash 2x (Android)
  │   ├── splash@3x.png             # Splash 3x (Android)
  │   ├── splash.storyboard          # Splash iOS
  │   └── animated_logo.svg         # Logo animado (SVG)
  └── images/
      └── placeholder.png           # 200x200 px
```

### 13.2 Especificaciones de logo.png

- **Formato:** PNG-24 con transparencia
- **Dimensiones:** 512x512 px
- **Fondo:** Blanco #FFFFFF
- **Area segura:** El diseno debe caber dentro de un cuadrado de 400x400 px centrado
- **Peso:** Menor a 100KB
- **Nombre:** `logo.png`

### 13.3 Especificaciones de animated_logo.svg

- **Formato:** SVG 1.1
- **Dimensiones de vista:** 200x200 px
- **Animaciones:** SMIL (para Android) o CSS (para web)
- **Elementos:**
  - Cuadrado redondeado (fondo blanco)
  - Texto "OCR" en azul
  - Linea de escaneo animada (opcional)
- **Nombre:** `animated_logo.svg`

---

## 14. CONFIGURACION DE FLUTTER NATIVE SPLASH

```yaml
# pubspec.yaml
dev_dependencies:
  flutter_native_splash: ^2.4.0

flutter_native_splash:
  color: "#FFFFFF"
  image: assets/splash/splash.png
  android: true
  ios: true
  web: false

  # Android 12+
  android_12:
    image: assets/splash/splash.png
    icon_background_color: "#FFFFFF"
    image_dark: assets/splash/splash.png
    icon_background_color_dark: "#FFFFFF"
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
- [ ] `assets/splash/splash.png` creado
- [ ] `assets/splash/animated_logo.svg` creado (opcional)
- [ ] `assets/images/placeholder.png` creado
- [ ] Assets declarados en pubspec.yaml

### Implementacion

- [ ] flutter_native_splash configurado
- [ ] Splash screen implementado en Flutter
- [ ] Animaciones del splash implementadas
- [ ] Tema de la app aplicado
- [ ] Componentes de UI estilizados
- [ ] Pruebas visuales en dispositivos reales

---
[FIN_ARCHIVO: design_system.md]
---
