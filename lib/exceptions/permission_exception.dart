import 'package:permission_handler/permission_handler.dart';

import 'ocr_exception.dart';

/// Un permiso requerido por la aplicacion fue denegado.
class PermissionDeniedException extends OcrException {
  final Permission permission;

  PermissionDeniedException(this.permission)
    : super('Permiso denegado: $permission');
}
