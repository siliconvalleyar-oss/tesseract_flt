# Guia de Contribucion

[INICIO_ARCHIVO: guia_contribucion.md]
# Guia de Contribucion

## Codigo de Conducta

Este proyecto adopta el Codigo de Conducta de Contributor Covenant. Se espera que todos los contribuyentes respeten las siguientes reglas:

- Ser respetuoso y constructivo en todas las interacciones
- Aceptar criticas constructivas de manera profesional
- Enfocarse en lo que es mejor para la comunidad
- Mostrar empatia hacia otros miembros de la comunidad

## Como Reportar Issues

### Antes de Reportar

1. Verificar que el issue no haya sido reportado previamente
2. Probar con la version mas reciente de la aplicacion
3. Recolectar informacion relevante (logs, dispositivos, version de Flutter)

### Plantilla de Reporte de Issue

```markdown
## Descripcion del Problema

[Descripcion clara y concisa del problema]

## Pasos para Reproducir

1. Ir a '...'
2. Hacer clic en '...'
3. Ver error '...'

## Comportamiento Esperado

[Descripcion de lo que deberia suceder]

## Comportamiento Actual

[Descripcion de lo que esta sucediendo]

## Informacion del Entorno

- Flutter Version: [e.g. 3.24.0]
- Dart Version: [e.g. 3.5.0]
- Sistema Operativo: [e.g. Android 14 / iOS 17.4]
- Dispositivo: [e.g. Samsung Galaxy S24]

## Logs

```
[Pegar logs relevantes aqui]
```

## Capturas de Pantalla

[Adjuntar capturas de pantalla si aplica]
```

### Tipos de Issues

- **Bug:** Comportamiento incorrecto o fallo de la aplicacion
- **Feature Request:** Solicitud de nueva funcionalidad
- **Documentation:** Problemas o mejoras en la documentacion
- **Question:** Preguntas sobre uso o implementacion

## Como Enviar Pull Requests

### Flujo de Trabajo

1. Fork el repositorio
2. Crear una rama desde `main`
3. Realizar cambios en la rama
4. Asegurar que los tests pasan
5. Commitear cambios con mensaje descriptivo
6. Push a GitHub
7. Crear Pull Request hacia `main`

### Checklist de Pull Request

- [ ] Los tests pasan localmente
- [ ] El codigo sigue las convenciones del proyecto
- [ ] La documentacion esta actualizada
- [ ] No hay conflictos con la rama main
- [ ] El commit tiene un mensaje claro y descriptivo

## Estilo de Codigo (Dart)

### Reglas de Formato

```bash
# Formatear codigo automaticamente
dart format lib/

# Analizar codigo en busca de problemas
dart analyze lib/

# Corregir problemas automaticamente
dart fix --apply
```

### Convenciones de Nombres

| Tipo | Convencion | Ejemplo |
|------|-----------|---------|
| Clases | PascalCase | OcrService |
| Metodos | camelCase | extractText |
| Variables | camelCase | imagePath |
| Constantes | camelCase | maxWidth |
| Archivos | snake_case | ocr_service.dart |
| Privados | guion bajo | _processImage |

### Estructura de Archivos

```dart
// 1. Importaciones (ordenadas)
import 'package:flutter/material.dart';
import 'package:flutter_tesseract_ocr/flutter_tesseract_ocr.dart';

// 2. Exportaciones (si aplica)
export 'ocr_exception.dart';

// 3. Clases principales
class OcrService {
  // Constantes estaticas
  static const String defaultLanguage = 'spa';

  // Variables de instancia
  final bool isInitialized;

  // Constructor
  OcrService({required this.isInitialized});

  // Metodos publicos
  Future<OcrResult> extractText(String imagePath) async {
    // Implementacion
  }

  // Metodos privados
  Future<void> _initialize() async {
    // Implementacion
  }
}
```

### Lineas Guia

- Limitar lineas a 80 caracteres
- Usar const constructores donde sea posible
- Preferir final para variables que no cambian
- Evitar cadenas magicas (usar constantes)
- Documentar funciones publicas con comentarios

### Ejemplo de Codigo Limpio

```dart
/// Servicio para extraer texto de imagenes usando OCR.
class OcrService {
  static const int _maxImageWidth = 1024;
  static const String _defaultLanguage = 'spa+eng';

  Future<OcrResult> extractText(String imagePath) async {
    final optimizedImage = await _optimizeImage(imagePath);
    final text = await _runOcr(optimizedImage, _defaultLanguage);
    return OcrResult(text: text, confidence: 1.0, language: _defaultLanguage, timestamp: DateTime.now());
  }

  Future<File> _optimizeImage(String imagePath) async {
    // Implementacion de optimizacion
  }

  Future<String> _runOcr(File imageFile, String language) async {
    // Implementacion de OCR
  }
}
```

## Guia de Commits

### Formato de Commit

```
<tipo>(<alcance>): <descripcion>

[ cuerpo opcional ]

[ pie opcional ]
```

### Tipos de Commit

| Tipo | Descripcion |
|------|-------------|
| feat | Nueva funcionalidad |
| fix | Correccion de bug |
| docs | Cambios en documentacion |
| style | Cambios de formato (espacios, punto y coma) |
| refactor | Refactorizacion de codigo |
| perf | Mejora de rendimiento |
| test | Agregar o modificar tests |
| chore | Cambios en proceso de build o herramientas |

### Ejemplos de Commits

```
feat(ocr): agregar soporte para idioma frances
fix(image): corregir rotacion en imagenes capturadas
docs(api): actualizar referencias de metodos
refactor(controller): separar logica de validacion
perf(ocr): optimizar procesamiento en segundo plano
test(ocr): agregar tests unitarios para OcrService
chore(deps): actualizar flutter_tesseract_ocr a v5.0.0
```

### Reglas de Commit

- Usar imperativo ("Agregar" no "Agregado")
- Primera linea maximo 50 caracteres
- Cuerpo del commit maximo 72 caracteres por linea
- Referenciar issues cuando aplique (#123)
- No hacer commit de secrets o claves

## Flujo de Trabajo Git

### Ramas Principales

```
main
  ├── develop
  │   ├── feature/ocr-multilanguage
  │   ├── feature/image-rotation
  │   ├── fix/camera-permissions
  │   └── refactor/controller-split
```

### Flujo de Feature Branch

```bash
# Actualizar rama main
git checkout main
git pull origin main

# Crear rama de feature
git checkout -b feature/nombre-feature

# Realizar cambios
git add .
git commit -m "feat: descripcion de cambios"

# Push a GitHub
git push origin feature/nombre-feature

# Crear Pull Request hacia main
```

### Flujo de Hotfix

```bash
# Crear rama de hotfix desde main
git checkout -b hotfix/nombre-bug main

# Corregir bug
git add .
git commit -m "fix: descripcion de la correccion"

# Merge a main
git checkout main
git merge hotfix/nombre-bug
git push origin main

# Merge a develop si existe
git checkout develop
git merge hotfix/nombre-bug
```

### Versionado

Se utiliza Semantic Versioning (SemVer):

- **MAJOR:** Cambios incompatibles en la API
- **MINOR:** Nueva funcionalidad compatible
- **PATCH:** Correcciones de bugs compatibles

Ejemplo: `v1.2.3` (Major: 1, Minor: 2, Patch: 3)

---
[FIN_ARCHIVO: guia_contribucion.md]
---
