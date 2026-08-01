# Guia de Publicacion

[INICIO_ARCHIVO: guia_publicacion.md]
# Guia de Publicacion

## Preparacion para Google Play Store

### Requisitos Previos

- Cuenta de desarrollador de Google Play (25 USD)
- Aplicacion firmada con clave de release
- Archivos de assets (iconos, capturas de pantalla)
- Politica de privacidad publicada

### Configuracion de Firma

#### Generar Clave de Firma

```bash
# Navegar al directorio android
cd android/app

# Generar clave de firma (solo una vez)
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# Configurar gradle.properties
echo "MYAPP_UPLOAD_STORE_FILE=upload-keystore.jks" >> ~/.gradle/gradle.properties
echo "MYAPP_UPLOAD_KEY_ALIAS=upload" >> ~/.gradle/gradle.properties
echo "MYAPP_UPLOAD_STORE_PASSWORD=<password>" >> ~/.gradle/gradle.properties
echo "MYAPP_UPLOAD_KEY_PASSWORD=<password>" >> ~/.gradle/gradle.properties
```

#### Configurar build.gradle

En `android/app/build.gradle`:

```gradle
android {
    signingConfigs {
        release {
            storeFile file(MYAPP_UPLOAD_STORE_FILE)
            storePassword MYAPP_UPLOAD_STORE_PASSWORD
            keyAlias MYAPP_UPLOAD_KEY_ALIAS
            keyPassword MYAPP_UPLOAD_KEY_PASSWORD
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
    }
}
```

### Generar Bundle de Android (AAB)

```bash
# Generar bundle de release
flutter build appbundle --release

# El archivo se genera en:
# build/app/outputs/bundle/release/app-release.aab
```

### Iconos y Assets

| Asset | Tamano | Formato |
|-------|--------|---------|
| Icono de la app | 512x512 px | PNG |
| Feature Graphic | 1024x500 px | PNG/JPEG |
| Captura de pantalla | 320x568 px | PNG/JPEG |
| Banner de promocion | 1024x500 px | PNG/JPEG |

### Publicar en Google Play Store

1. Ir a https://play.google.com/console
2. Crear nueva aplicacion
3. Completar informacion de la tienda (nombre, descripcion, icono)
4. Subir el bundle AAB
5. Configurar contenido (clasificacion por edad, objetivo)
6. Enviar para revision

## Preparacion para Apple App Store

### Requisitos Previos

- Cuenta de desarrollador de Apple (99 USD/ano)
- Mac con Xcode instalado
- Certificados de firma configurados
- App ID registrado en Apple Developer Portal

### Configuracion de Firma en Xcode

1. Abrir `ios/Runner.xcworkspace` en Xcode
2. Seleccionar el proyecto Runner
3. Ir a Signing & Capabilities
4. Seleccionar el equipo de desarrollo
5. Configurar Bundle Identifier
6. Habilitar automatic signing

### Generar Build de iOS

```bash
# Limpiar build anterior
flutter clean

# Obtener dependencias
flutter pub get

# Compilar para iOS
flutter build ios --release

# Archivo generado en:
# build/ios/ipa/FlutterOCRApp.ipa
```

### Archivo IPA

Para generar el archivo IPA:

```bash
# Navegar al directorio ios
cd ios

# Archive desde Xcode
xcodebuild -workspace Runner.xcworkspace -scheme Runner -configuration Release archive -archivePath build/Runner.xcarchive

# Exportar IPA
xcodebuild -exportArchive -archivePath build/Runner.xcarchive -exportPath build/ios/ipa -exportOptionsPlist ExportOptions.plist
```

### Configuracion de ExportOptions.plist

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>app-store</string>
    <key>uploadBitcode</key>
    <true/>
    <key>compileBitcode</key>
    <true/>
    <key>destination</key>
    <string>export</string>
</dict>
</plist>
```

### Iconos y Assets para iOS

| Asset | Tamano | Notas |
|-------|--------|-------|
| App Icon | 1024x1024 px | Sin transparencia |
| App Store Icon | 1024x1024 px | PNG sin canal alpha |
| Capturas de pantalla | 1290x2796 px | iPhone 15 Pro Max |

### Publicar en App Store

1. Ir a App Store Connect: https://appstoreconnect.apple.com
2. Crear nueva aplicacion
3. Completar informacion (nombre, categoria, descripcion)
4. Subir el archivo IPA via Xcode o Transporter
5. Configurar metadata y capturas de pantalla
6. Enviar para revision a Apple

## Generacion de Builds

### Comandos de Build

```bash
# Android APK (debug)
flutter build apk --debug

# Android APK (release)
flutter build apk --release

# Android App Bundle (release)
flutter build appbundle --release

# iOS IPA (requiere Mac)
flutter build ios --release

# Build universal (todas las plataformas)
flutter build apk --release
flutter build appbundle --release
flutter build ios --release
```

### Verificar Build

```bash
# Verificar APK
flutter install --release

# Verificar informacion del build
flutter build apk --release --info
```

## Checklist de Revision

### Pre-Lanzamiento

- [ ] La aplicacion se ejecuta sin errores en modo release
- [ ] Los permisos estan correctamente configurados en ambos sistemas
- [ ] El procesamiento OCR funciona correctamente
- [ ] Los textos se copian correctamente al portapapeles
- [ ] Los archivos se guardan correctamente en almacenamiento
- [ ] La aplicacion maneja errores gracefully (sin permisos, sin camara)
- [ ] La interfaz es responsiva en diferentes tamanos de pantalla
- [ ] Los assets (iconos, imagenes) estan incluidos en el build
- [ ] El versionado de la aplicacion esta actualizado (pubspec.yaml)
- [ ] El nombre del paquete es correcto (Android/iOS)
- [ ] Los datos de idioma OCR estan incluidos en los assets

### Google Play Store

- [ ] Descripcion completa de la aplicacion
- [ ] Capturas de pantalla de alta calidad
- [ ] Icono de la aplicacion (512x512 px)
- [ ] Politica de privacidad publicada
- [ ] Clasificacion por edad completada
- [ ] Datos de contacto del desarrollador
- [ ] Bundle AAB generado y firmado

### Apple App Store

- [ ] Descripcion completa de la aplicacion
- [ ] Capturas de pantalla de alta calidad
- [ ] Icono de la aplicacion (1024x1024 px)
- [ ] Politica de privacidad URL
- [ ] Informacion de exportacion de Apple
- [ ] IPA generado y firmado
- [ ] Metadata completada en App Store Connect

## Estrategias de Marketing

### Optimizacion de Tienda (ASO)

1. **Nombre de la aplicacion:** Incluir palabras clave relevantes (OCR, Escaner de Texto, Reconocimiento de Texto)
2. **Descripcion:** Destacar caracteristicas principales: offline, rapido, multilenguaje
3. **Palabras clave:** OCR, escaner, texto, camara, galeria, offline
4. **Icono atractivo:** Diseño limpio y reconocible
5. **Capturas de pantalla:** Mostrar flujo completo de la aplicacion

### Promocion Inicial

1. Compartir en redes sociales (Twitter, LinkedIn)
2. Publicar en foros de desarrollo (Reddit r/FlutterDev)
3. Crear contenido demostrativo (video tutorial)
4. Contactar blogueros de tecnologia
5. Participar en comunidades de Flutter

### Retencion de Usuarios

1. Actualizaciones regulares con nuevas funcionalidades
2. Responder rapidamente a reviews en las tiendas
3. Implementar feedback de usuarios
4. Monitorear metricas de uso y crash reports

---
[FIN_ARCHIVO: guia_publicacion.md]
---
