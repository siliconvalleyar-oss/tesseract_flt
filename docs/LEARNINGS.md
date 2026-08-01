# LEARNINGS - Reglas y Aprendizajes del Proyecto Velocity

## Git / Versionado

**Todo push debe llevar su tag.** No se pushea sin tag. El tag identifica la versión.

### Flujo de versionado

1. Obtener el último tag publicado (ej: `v1.0.0`).
2. El archivo `VERSION` debe coincidir con ese tag (sin `v`).
3. Calcular la siguiente versión: `tag + 0.0.1` (ej: `v1.0.0` → `1.0.1`).
4. Actualizar `VERSION` a la nueva versión.
5. Confirmar cambios y pushear con el nuevo tag.

### Reglas

- **Los mensajes de commit deben seguir conventional commits**: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`, `test:`.
- **No eliminar tags publicados.** Si hay error, crear nuevo tag.
- **El tag y `VERSION` siempre deben coincidir** (tag con `v`, `VERSION` sin `v`).
- **VERSION siempre refleja el último tag.** El archivo `VERSION` en la raíz del proyecto debe contener exactamente el número del último tag publicado (sin prefijo `v`). Ejemplo: si el último tag es `v1.0.5`, el archivo `VERSION` contiene `1.0.5`.
- **Cada commit significativo debe tener su tag.** No se salta ningún número de versión. Si se salta un número, se pierde la secuencia.
- **Tag = VERSION.** Cada vez que se hace push de un tag, el archivo `VERSION` debe actualizarse al mismo número (sin `v`). La relación es: `git tag v1.0.5` → `VERSION` = `1.0.5`.
- **El ciclo patch 0-9 es obligatorio.** No se puede pasar de `v1.0.9` a `v1.1.1`. Debe ir a `v1.1.0`. Esto asegura que cada minor tenga exactamente 10 patches.
- **No se puede retroceder de versión.** Una vez publicado un tag, no se puede reemplazar. Si hay un error, se crea un nuevo tag con el siguiente número en la secuencia.
- **El archivo VERSION empieza en 1.0.0** que corresponde al tag `v1.0.0`.

### ¿Para qué sirve este esquema?

- Cada versión es única e inmutable
- Se puede saber exactamente cuántas versiones han existido
- No hay ambigüedad sobre qué versión sigue
- Compatible con semver estricto

### Primeros 100 tags

| # | Tag | # | Tag | # | Tag | # | Tag | # | Tag |
|---|------|---|------|---|------|---|------|---|------|
| 1 | v1.0.0 | 21 | v1.2.0 | 41 | v1.4.0 | 61 | v1.6.0 | 81 | v1.8.0 |
| 2 | v1.0.1 | 22 | v1.2.1 | 42 | v1.4.1 | 62 | v1.6.1 | 82 | v1.8.1 |
| 3 | v1.0.2 | 23 | v1.2.2 | 43 | v1.4.2 | 63 | v1.6.2 | 83 | v1.8.2 |
| 4 | v1.0.3 | 24 | v1.2.3 | 44 | v1.4.3 | 64 | v1.6.3 | 84 | v1.8.3 |
| 5 | v1.0.4 | 25 | v1.2.4 | 45 | v1.4.4 | 65 | v1.6.4 | 85 | v1.8.4 |
| 6 | v1.0.5 | 26 | v1.2.5 | 46 | v1.4.5 | 66 | v1.6.5 | 86 | v1.8.5 |
| 7 | v1.0.6 | 27 | v1.2.6 | 47 | v1.4.6 | 67 | v1.6.6 | 87 | v1.8.6 |
| 8 | v1.0.7 | 28 | v1.2.7 | 48 | v1.4.7 | 68 | v1.6.7 | 88 | v1.8.7 |
| 9 | v1.0.8 | 29 | v1.2.8 | 49 | v1.4.8 | 69 | v1.6.8 | 89 | v1.8.8 |
| 10 | v1.0.9 | 30 | v1.2.9 | 50 | v1.4.9 | 70 | v1.6.9 | 90 | v1.8.9 |
| 11 | v1.1.0 | 31 | v1.3.0 | 51 | v1.5.0 | 71 | v1.7.0 | 91 | v1.9.0 |
| 12 | v1.1.1 | 32 | v1.3.1 | 52 | v1.5.1 | 72 | v1.7.1 | 92 | v1.9.1 |
| 13 | v1.1.2 | 33 | v1.3.2 | 53 | v1.5.2 | 73 | v1.7.2 | 93 | v1.9.2 |
| 14 | v1.1.3 | 34 | v1.3.3 | 54 | v1.5.3 | 74 | v1.7.3 | 94 | v1.9.3 |
| 15 | v1.1.4 | 35 | v1.3.4 | 55 | v1.5.4 | 75 | v1.7.4 | 95 | v1.9.4 |
| 16 | v1.1.5 | 36 | v1.3.5 | 56 | v1.5.5 | 76 | v1.7.5 | 96 | v1.9.5 |
| 17 | v1.1.6 | 37 | v1.3.6 | 57 | v1.5.6 | 77 | v1.7.6 | 97 | v1.9.6 |
| 18 | v1.1.7 | 38 | v1.3.7 | 58 | v1.5.7 | 78 | v1.7.7 | 98 | v1.9.7 |
| 19 | v1.1.8 | 39 | v1.3.8 | 59 | v1.5.8 | 79 | v1.7.8 | 99 | v1.9.8 |
| 20 | v1.1.9 | 40 | v1.3.9 | 60 | v1.5.9 | 80 | v1.7.9 | 100 | v1.9.9 |

---

## Git Push — Credenciales y Token

### Problema

El push falla con `403 Permission denied` cuando se usa HTTPS con el remote.

### Causa

El credential helper del sistema almacena credenciales que no tienen permisos de escritura en el repositorio.

### Solución — Token en config global

El token de GitHub (`ghp_...`) está configurado en la **config global de git**:

```bash
# Verificar token (NO compartir estos datos)
git config --global --list | grep -i "user.password"
```

Salida esperada:
```
user.password=ghp_XXXXXXX
user.name=USUARIO
user.email=EMAIL@gmail.com
```

### Proceso de Push

```bash
# 1. Temporalmente configurar remote con token
git remote set-url origin https://USUARIO:<TOKEN>@github.com/USUARIO/REPOSITORIO.git

# 2. Push
git push origin main --tags

# 3. Limpiar remote (quitar token de la URL)
git remote set-url origin https://github.com/USUARIO/REPOSITORIO.git
```

**IMPORTANTE:** Siempre limpiar la URL después del push para no exponer el token.

### Verificación de credenciales

```bash
# Verificar remote actual
git remote -v

# Verificar usuario git
git config user.name
git config user.email

# Verificar acceso al remote
git ls-remote origin

# Verificar estado
git status
git log --oneline -5
```

---

## Cómo buscar credenciales en esta PC

### Credenciales de Git (GitHub)

El credential helper de git puede estar configurado como `store`, lo que significa
que las credenciales se guardan en texto plano en un archivo local.

**Ubicación del archivo de credenciales:**
```
~/.git-credentials
```

**Formato del archivo** (cada línea es un repo):
```
https://USUARIO:TOKEN@github.com
```

**Cómo verificar sin exponer la clave:**
```bash
# Verificar que el archivo existe (sin mostrar contenido)
ls -la ~/.git-credentials

# Verificar que el credential helper está activo
git config --global credential.helper
# Salida esperada: store

# Verificar que las credenciales funcionan (autentica sin mostrar token)
git ls-remote origin 2>&1 | head -3

# Verificar usuario configurado
git config user.name
git config user.email
```

**Si el archivo no existe o las credenciales fallan:**
```bash
# Crear el archivo (el formato es una URL por línea)
echo "https://USUARIO:TOKEN_GITHUB@github.com" > ~/.git-credentials
chmod 600 ~/.git-credentials

# O configurar via git config
git config --global credential.helper store
```

**Ubicación alternativa (configuración global):**
```
~/.gitconfig
```
Contiene `user.name`, `user.email` y `credential.helper`.

### macOS Keychain

Las credenciales de GitHub se pueden almacenar en:
```bash
security find-internet-password -s "github.com" -a "USUARIO"
```

---

## Variables de Entorno Útiles

```bash
# Home del usuario
echo $HOME          # /home/optimus o /Users/usuario

# Config de git
echo $GIT_CONFIG_GLOBAL  # ~/.gitconfig por defecto

# Temp directory
echo $TMPDIR        # /tmp o /var/tmp
```

---

## Resumen de Ubicaciones Importantes

| Archivo | Ubicación | Contenido |
|---------|-----------|-----------|
| Credenciales git | `~/.git-credentials` | Token GitHub en URL |
| Config git global | `~/.gitconfig` | user, email, credential.helper |
| Config Flutter | `~/.config/flutter/` | Configuración de Flutter SDK |
| Pub cache | `~/.pub-cache/` | Paquetes Dart/Flutter cacheados |
| Android SDK | `~/Android/Sdk/` | SDK de Android (si aplica) |
| Proyecto | `./` | Código fuente de Velocity |

---

## Errores Comunes

### 403 Permission denied
- **Causa:** usuario sin permisos de escritura
- **Solución:** usar token con permisos de push

### SSH Permission denied
- **Causa:** SSH key no configurada en la cuenta
- **Solución:** agregar `~/.ssh/id_ed25519.pub` en GitHub → Settings → SSH Keys

### Flutter pub get falla
- **Causa:** cache corrupta o sin conexión
- **Solución:** `flutter clean && flutter pub get`

### Android build falla
- **Causa:** Gradle desactualizado o SDK faltante
- **Solución:** `cd android && ./gradlew clean && cd .. && flutter clean`

### iOS build falla
- **Causa:** CocoaPods desactualizado
- **Solución:** `cd ios && pod deintegrate && pod install`

---

## Licencias

### Flutter/Dart
- Flutter framework: BSD-3-Clause
- Dart SDK: BSD-3-Clause

### Paquetes Principales
- `internet_speed_test`: MIT
- `dart_ping`: BSD-3-Clause
- `network_info_plus`: BSD-3-Clause
- `fl_chart`: BSD-3-Clause
- `provider`: MIT
- `hive`: Apache-2.0

### Proyecto Velocity
- Licencia: MIT (ver `LICENSE.md`)

### Ubicación de archivos de licencia
- Paquetes: `~/.pub-cache/hosted/pub.dev/`
- Flutter SDK: `$FLUTTER_ROOT/LICENSE`
- Proyecto: `./LICENSE` o `./LICENSE.md`

---

## Sesión Liquid Glass (v1.0.1)

Aplicación de la estética "Liquid Glass" de la app de referencia (`export_skill/`) a
`tesseract_flt`, en la rama `feature/liquid-glass-ui`.

### Qué se hizo

- **Tema** (`lib/theme/app_theme.dart` reescrito): paleta Liquid Glass — primary `#6C63FF`,
  secondary `#FF6584`, accent `#00D9FF`; dark `#0D0D2B`/`#1A1A3E`/`#252550`, light
  `#F5F5FF`/`#FFFFFF`/`#EEEEFF`. Helpers `AppTheme.textPrimary/textSecondary/surface/card(context)`,
  `primaryGradient`, `backgroundGradient(brightness)`, `lightTheme`/`darkTheme` (Material 3).
- **Widgets nuevos** (sin dependencias nuevas, solo Flutter SDK):
  - `lib/widgets/gradient_background.dart` — fondo gradiente según brightness.
  - `lib/widgets/glassmorphism.dart` — `GlassCard` y `GlassButton` (BackdropFilter + blur + gradientes translúcidos).
  - `lib/widgets/liquid_bar.dart` — barra líquida animada (CustomPaint, senos con fase animada).
  - `lib/widgets/theme_transition_overlay.dart` — reveal radial de 700 ms (ClipPath + agujero circular expandiéndose desde el punto del tap).
- **Tema dark/light** (`lib/controllers/theme_controller.dart`): `ThemeController` (ChangeNotifier)
  con `toggle(offset)`; `lib/main.dart` lo registra en `MultiProvider`; `lib/app/app.dart` usa
  `theme`/`darkTheme`/`themeMode` y en `builder` monta el overlay sobre el árbol mientras
  `overlayVisible`. `ThemeController.toggle` guarda el color del tema ACTUAL como `overlayColor`
  (el overlay cubre con el color viejo y el agujero revela el nuevo).
- **Vistas reestiladas**: splash (gradiente + icono + textos con el tema), menú principal
  (GlassCard + LiquidBar + `_ThemeToggleButton` en la esquina superior derecha con
  `onTapDown`→`globalPosition` para el origen del reveal), galería y resultado (GlassCard +
  LiquidBar para la barra de confianza, botones de acción en vidrio). `camera_view.dart` se
  dejó en negro (vista previa a pantalla completa).
- **Icono launcher** (`assets/icon_launcher.svg` + foreground): gradiente `#6C63FF`→`#FF6584`,
  "OCR" blanco, barra de escaneo `#00D9FF`→blanco. Regenerados los PNG con `rsvg-convert` y
  aplicados con `dart run flutter_launcher_icons`; `adaptive_icon_background` a `#6C63FF`.
- **`export_skill/`** (copia de referencia de la app original, otro proyecto) quedó excluido
  del análisis (`analysis_options.yaml` → `analyzer.exclude: [export_skill/**]`) y de git
  (`.gitignore`).

### Bugs encontrados y corregidos

1. **Stack del menú no ocupaba todo el ancho**: con `fit` loose, el `Stack` se encogía al
   contenido (ancho 268 en vez de 411 logical) y el `Positioned` del toggle quedaba lejos de
   la esquina. Fix: `fit: StackFit.expand`.
2. **`adb shell input tap` no disparaba el GestureDetector** (down+up instantáneo). Fix de
   verificación: `adb shell input swipe X Y X Y 120`. Los taps usan coordenadas físicas que
   incluyen la status bar (128 px en el emulador).

### Verificación

- `flutter analyze` → "No issues found!"; `flutter test` → 2/2 OK.
- `flutter build apk --debug` OK; instalado con `-r` en emulador y Redmi.
- Emulador: splash con gradiente, menú light y dark (muestreo de píxeles), toggle light↔dark
  verificado, galería abre el photo picker del sistema.
- El picker hizo ANR en el emulador recién arrancado (flakiness del media provider, no de la
  app); se recupera con `am force-stop com.android.providers.media.module`.
- El Redmi estaba en primer plano con otra app (cad_viewer): se verificó el menú por VM service
  y no se interfirió con la app ajena.

### Release

- `VERSION` = `1.0.1`, tag `v1.0.1`, commit `feat: liquid glass UI con toggle de tema claro/oscuro` (174d3d3), pusheado en `feature/liquid-glass-ui --tags`.

