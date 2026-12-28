import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../domain/camera_scanner_service.dart';

/// Real device implementation of [CameraScannerService] using `permission_handler`.
class PermissionHandlerCameraService implements CameraScannerService {
  const PermissionHandlerCameraService();

  @override
  Future<CameraPermissionOutcome> checkPermission() async {
    try {
      final status = await ph.Permission.camera.status;
      return mapPermissionStatus(status);
    } on PlatformException {
      return CameraPermissionOutcome.unavailable;
    } on MissingPluginException {
      return CameraPermissionOutcome.unavailable;
    }
  }

  @override
  Future<CameraPermissionOutcome> requestPermission() async {
    try {
      final status = await ph.Permission.camera.request();
      return mapPermissionStatus(status);
    } on PlatformException {
      return CameraPermissionOutcome.unavailable;
    } on MissingPluginException {
      return CameraPermissionOutcome.unavailable;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await ph.openAppSettings();
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

/// Maps a `permission_handler` status to our domain [CameraPermissionOutcome].
CameraPermissionOutcome mapPermissionStatus(ph.PermissionStatus status) {
  if (status.isGranted || status.isProvisional) {
    return CameraPermissionOutcome.granted;
  }
  if (status.isPermanentlyDenied) {
    return CameraPermissionOutcome.permanentlyDenied;
  }
  if (status.isRestricted) {
    return CameraPermissionOutcome.restricted;
  }
  if (status.isLimited) {
    return CameraPermissionOutcome.limited;
  }
  return CameraPermissionOutcome.denied;
}
