import 'dart:io';

import 'package:permission_handler/permission_handler.dart' as ph;

import '../exceptions/permission_exception.dart';

/// Utilidad para gestion de permisos del sistema.
class PermissionsHelper {
  PermissionsHelper._();

  /// Solicita el permiso de camara. Retorna true si fue concedido.
  static Future<bool> requestCameraPermission() async {
    try {
      if (await ph.Permission.camera.isGranted) return true;
      final ph.PermissionStatus status = await ph.Permission.camera.request();
      if (status.isGranted) return true;
      throw PermissionDeniedException(ph.Permission.camera);
    } on PermissionDeniedException {
      rethrow;
    } catch (e) {
      throw PermissionDeniedException(ph.Permission.camera);
    }
  }

  /// Solicita el permiso de acceso a la galeria de imagenes.
  static Future<bool> requestGalleryPermission() async {
    try {
      if (await ph.Permission.photos.isGranted) return true;
      final ph.PermissionStatus status = await ph.Permission.photos.request();
      if (status.isGranted) return true;
      throw PermissionDeniedException(ph.Permission.photos);
    } on PermissionDeniedException {
      rethrow;
    } catch (e) {
      throw PermissionDeniedException(ph.Permission.photos);
    }
  }

  /// Solicita el permiso de almacenamiento. En Android 11+ solicita
  /// el acceso a "todos los archivos" (MANAGE_EXTERNAL_STORAGE).
  static Future<bool> requestStoragePermission() async {
    try {
      if (Platform.isAndroid) {
        if (await ph.Permission.manageExternalStorage.isGranted) return true;
        final ph.PermissionStatus status = await ph
            .Permission
            .manageExternalStorage
            .request();
        if (status.isGranted) return true;
        throw PermissionDeniedException(ph.Permission.manageExternalStorage);
      }
      if (await ph.Permission.storage.isGranted) return true;
      final ph.PermissionStatus status = await ph.Permission.storage.request();
      if (status.isGranted) return true;
      throw PermissionDeniedException(ph.Permission.storage);
    } on PermissionDeniedException {
      rethrow;
    } catch (e) {
      throw PermissionDeniedException(ph.Permission.storage);
    }
  }

  /// Abre la pantalla de configuracion de la aplicacion del sistema.
  static Future<void> openAppSettings() async {
    await ph.openAppSettings();
  }
}
