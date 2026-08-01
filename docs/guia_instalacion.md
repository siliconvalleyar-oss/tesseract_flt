# Guia de Instalacion

[INICIO_ARCHIVO: guia_instalacion.md]
# Guia de Instalacion

## Requisitos Previos

Antes de comenzar, asegurese de tener instaladas las siguientes herramientas:

| Herramienta | Version Minima | Descripcion |
|-------------|----------------|-------------|
| Flutter SDK | 3.24.0 | Framework de desarrollo |
| Dart SDK | 3.5.0 | Incluido con Flutter |
| Android Studio | Electric Eel | IDE para Android |
| Xcode | 14.0 | IDE para iOS |
| Git | 2.40.0 | Control de versiones |
| CocoaPods | 1.14.0 | Dependencias iOS |

## Configuracion del Entorno de Desarrollo

### Flutter SDK

```bash
# Verificar instalacion de Flutter
flutter --version

# Verificar configuracion completa
flutter doctor
```

Si Flutter no esta instalado, descarguelo desde: https://docs.flutter.dev/get-started/install

### Configuracion de Android Studio

1. Instalar Android Studio desde https://developer.android.com/studio
2. Abrir Android Studio > Settings > Plugins
3. Instalar los plugins: Flutter y Dart
4. Configurar el SDK de Android: Settings > Languages & Frameworks > Android SDK
5. Configurar un emulador Android: Tools > Device Manager

### Configuracion de Xcode (solo macOS)

```bash
# Instalar Xcode desde App Store
# Instalar herramientas de linea de comandos
xcode-select --install

# Aceptar licencia de Xcode
sudo xcodebuild -license accept
```

## Clonacion del Repositorio

```bash
# Clonar el repositorio
git clone https://github.com/usuario/flutter_ocr_app.git
cd flutter_ocr_app

# Verificar rama actual
git branch
```

## Instalacion de Dependencias

```bash
# Obtener dependencias de pubspec.yaml
flutter pub get

# Verificar que todas las dependencias se instalaron correctamente
flutter pub deps
```

## Configuracion para Android

### AndroidManifest.xml

Agregar los siguientes permisos en `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
    <uses-permission android:name="android.permission.INTERNET" />
</manifest>
```

### build.gradle (Module: app)

En `android/app/build.gradle`, verificar la configuracion de minSdkVersion:

```gradle
android {
    defaultConfig {
        minSdkVersion 21
        targetSdkVersion 34
    }
}
```

### build.gradle (Project)

En `android/build.gradle`, verificar la version de Kotlin y Gradle:

```gradle
buildscript {
    dependencies {
        classpath 'com.android.tools.build:gradle:8.5.0'
        classpath 'org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.24'
    }
}
```

## Configuracion para iOS

### Info.plist

Agregar las siguientes claves en `ios/Runner/Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>Se requiere acceso a la camara para capturar imagenes y extraer texto mediante OCR.</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>Se requiere acceso a la galeria para seleccionar imagenes y extraer texto mediante OCR.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>Se requiere acceso para guardar imagenes procesadas.</string>
<key>NSDocumentsFolderUsageDescription</key>
<string>Se requiere acceso para guardar archivos de texto extraidos.</string>
```

### Podfile

En `ios/Podfile`, configurar la version de plataforma:

```ruby
platform :ios, '12.0'
```

### Instalacion de CocoaPods

```bash
# Navegar al directorio iOS
cd ios

# Instalar dependencias de CocoaPods
pod install

# Verificar instalacion
pod --version
```

## Ejecucion en Dispositivo o Emulador

### Android

```bash
# Listar dispositivos conectados
flutter devices

# Ejecutar en dispositivo conectado
flutter run

# Ejecutar en modo debug
flutter run --debug

# Ejecutar en modo release
flutter run --release
```

### iOS

```bash
# Listar simuladores disponibles
flutter devices

# Ejecutar en simulador
flutter run -d iPhone-15

# Compilar para dispositivo fisico
flutter build ios --release
```

## Solucion de Problemas Comunes

### Problema: Gradle build failed

```bash
# Limpiar cache de Gradle
cd android
./gradlew clean

# Volver al directorio raiz
cd ..
flutter clean
flutter pub get
```

### Problema: Permisos de camara denegados en Android

1. Verificar que los permisos esten declarados en AndroidManifest.xml
2. Verificar que el plugin permission_handler este configurado correctamente
3. Desinstalar la aplicacion del dispositivo y volver a instalarla

### Problema: Pod install falla en iOS

```bash
cd ios
pod repo update
pod install --repo-update
cd ..
```

### Problema: No se detecta el dispositivo

- Android: Habilitar depuracion USB en el dispositivo
- iOS: Conectar el dispositivo y confiar en el equipo

---
[FIN_ARCHIVO: guia_instalacion.md]
---
