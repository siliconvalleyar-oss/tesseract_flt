================================================================================
                      PETICIÓN COMPLETA PARA IA - MODO ASCII
================================================================================

[INICIO DE PETICION]

POR FAVOR, GENERA LA DOCUMENTACIÓN COMPLETA EN FORMATO MARKDOWN (.md) PARA UNA
APLICACIÓN MÓVIL FLUTTER DE RECONOCIMIENTO ÓPTICO DE CARACTERES (OCR).

===============================================================================
REQUISITOS DE LA APLICACIÓN
===============================================================================

NOMBRE DEL PROYECTO: flutter_ocr_app
PLATAFORMAS: Android e iOS
FUNCIONALIDAD PRINCIPAL:
  - Capturar imágenes con la cámara del dispositivo
  - Seleccionar imágenes de la galería
  - Extraer texto de las imágenes usando OCR
  - Mostrar el texto extraído en pantalla
  - Copiar el texto al portapapeles
  - Guardar el texto en un archivo de texto

TECNOLOGÍAS A UTILIZAR:
  - Flutter SDK (última versión estable)
  - Plugin de OCR: flutter_ocr_native (o tesseract_ocr)
  - Plugin de cámara: camera
  - Plugin de galería: image_picker
  - Plugin de almacenamiento: path_provider
  - Plugin de portapapeles: flutter_clipboard

===============================================================================
DOCUMENTACIÓN REQUERIDA (ARCHIVOS .md)
===============================================================================

1. README.md
   - Descripción del proyecto
   - Características principales
   - Capturas de pantalla (marcadores de posición)
   - Requisitos del sistema
   - Instalación y configuración
   - Uso básico
   - Estructura del proyecto
   - Tecnologías utilizadas
   - Contribución
   - Licencia

2. guia_instalacion.md
   - Requisitos previos (Flutter SDK, Android Studio, Xcode)
   - Configuración del entorno de desarrollo
   - Clonación del repositorio
   - Instalación de dependencias
   - Configuración para Android (AndroidManifest.xml, build.gradle)
   - Configuración para iOS (Info.plist, Podfile)
   - Ejecución en dispositivo/emulador
   - Solución de problemas comunes

3. guia_desarrollo.md
   - Estructura de carpetas detallada
   - Explicación de cada componente
   - Flujo de trabajo de la aplicación
   - Gestión de estado (Provider o Riverpod)
   - Manejo de errores
   - Pruebas unitarias y de widgets
   - Buenas prácticas implementadas

4. guia_ocr.md
   - Explicación del motor OCR elegido
   - Configuración del plugin OCR
   - Formatos de imagen soportados
   - Idiomas soportados
   - Optimización de rendimiento
   - Preprocesamiento de imágenes (escalado, rotación)
   - Límites y restricciones
   - Mejores prácticas para obtener resultados precisos

5. api_reference.md
   - Clases principales
   - Métodos públicos
   - Parámetros y retornos
   - Ejemplos de uso
   - Manejo de excepciones

6. guia_publicacion.md
   - Preparación para Google Play Store
   - Preparación para Apple App Store
   - Generación de builds (APK, AAB, IPA)
   - Iconos y assets
   - Configuración de firmado
   - Checklist de revisión
   - Estrategias de marketing

7. guia_contribucion.md
   - Código de conducta
   - Cómo reportar issues
   - Cómo enviar pull requests
   - Estilo de código (Dart)
   - Guía de commits
   - Flujo de trabajo Git

8. CHANGELOG.md
   - Historial de versiones
   - Fechas de lanzamiento
   - Cambios, mejoras y correcciones

9. checklist_desarrollo.md
   - Fases del proyecto
   - Tareas pendientes
   - Prioridades
   - Estado de cada tarea
   - Dependencias externas

===============================================================================
FORMATO DE SALIDA ESPECIFICADO
===============================================================================

CADA ARCHIVO DEBE ENTREGARSE CON LA SIGUIENTE ESTRUCTURA:

---
[INICIO_ARCHIVO: nombre_del_archivo.md]
---
[CONTENIDO COMPLETO DEL ARCHIVO EN MARKDOWN]
---
[FIN_ARCHIVO: nombre_del_archivo.md]
---

LOS SEPARADORES DEBEN SER EXACTAMENTE IGUALES PARA PODER PARSEARLOS FÁCILMENTE.

===============================================================================
REQUISITOS ADICIONALES DE CONTENIDO
===============================================================================

- UTILIZAR SOLO CARACTERES ASCII (NO usar emojis ni caracteres especiales UTF-8)
- CÓDIGOS DE EJEMPLO EN DART DEBEN ESTAR FORMATEADOS CON TRIPLE BACKTICK Y EL IDIOMA "dart"
- COMANDOS DE TERMINAL CON TRIPLE BACKTICK Y EL IDIOMA "bash"
- USAR TABLAS PARA COMPARATIVAS Y REQUISITOS
- INCLUIR DIAGRAMAS DE FLUJO EN ASCII DENTRO DE BLOQUES DE CÓDIGO
- TODOS LOS NOMBRES DE ARCHIVOS Y CARPETAS EN MINÚSCULAS Y CON GUIONES BAJOS
- EXPLICACIONES CLARAS Y DETALLADAS EN ESPAÑOL (o inglés si se prefiere)
- INCLUIR ENLACES A DOCUMENTACIÓN OFICIAL DE CADA TECNOLOGÍA

===============================================================================
CONSIDERACIONES DE PRIVACIDAD Y SEGURIDAD
===============================================================================

- EL PROCESAMIENTO DEBE SER 100% LOCAL (OFFLINE)
- NO ENVIAR NINGUNA IMAGEN A SERVIDORES EXTERNOS
- SOLICITAR PERMISOS DE CÁMARA Y ALMACENAMIENTO EXPLÍCITAMENTE
- MANEJAR CASOS DE ERROR (SIN CÁMARA, SIN PERMISOS, IMAGEN CORRUPTA)
- RESPETAR LAS POLÍTICAS DE PRIVACIDAD DE GOOGLE Y APPLE

===============================================================================
EJEMPLO DE ESTRUCTURA DE CARPETAS ESPERADA
===============================================================================

lib/
  ├── main.dart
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
  └── widgets/
      ├── custom_button.dart
      └── loading_indicator.dart

assets/
  ├── images/
  │   └── placeholder.png
  └── fonts/
      └── (si aplica)

===============================================================================
ENTREGABLE ESPERADO
===============================================================================

UN ÚNICO BLOQUE DE TEXTO CONTENIENDO TODOS LOS ARCHIVOS .md
CADA ARCHIVO DELIMITADO POR [INICIO_ARCHIVO] y [FIN_ARCHIVO]
TEXTOS EN INGLÉS O ESPAÑOL (CONSISTENTE EN TODA LA DOCUMENTACIÓN)

===============================================================================
INSTRUCCIONES FINALES
===============================================================================

1. GENERAR TODOS LOS ARCHIVOS .md EN UN SOLO BLOQUE DE TEXTO
2. NO OMITIR NINGÚN ARCHIVO SOLICITADO
3. INCLUIR EJEMPLOS DE CÓDIGO FUNCIONALES
4. DETALLAR LOS PASOS DE INSTALACIÓN Y CONFIGURACIÓN PASO A PASO
5. INCLUIR NOTAS DE SOLUCIÓN DE PROBLEMAS FRECUENTES
6. ASEGURAR QUE LA DOCUMENTACIÓN SEA AUTOCONTENIDA Y COMPLETA
7. UTILIZAR ÚNICAMENTE CARACTERES ASCII EN TODO EL TEXTO

[FIN DE PETICION]
================================================================================
