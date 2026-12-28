import '../../students/domain/student.dart';

/// Every camera permission outcome the QR scanner UI handles explicitly.
enum CameraPermissionOutcome {
  granted,
  denied,
  permanentlyDenied,
  restricted,
  limited,
  unavailable,
}

/// Returns a clear, user-facing message for each [CameraPermissionOutcome].
String cameraPermissionMessage(CameraPermissionOutcome outcome) =>
    switch (outcome) {
      CameraPermissionOutcome.granted =>
        'Camera is ready. Point it at a student ID QR code.',
      CameraPermissionOutcome.denied =>
        'Camera access was denied. Allow camera permission to scan QR codes, or pick a student below.',
      CameraPermissionOutcome.permanentlyDenied =>
        'Camera permission is permanently denied. Open app settings to enable it, or pick a student below.',
      CameraPermissionOutcome.restricted =>
        'Camera access is restricted on this device (for example by parental or school policy). Use manual selection below.',
      CameraPermissionOutcome.limited =>
        'Camera access is limited. You can still scan when available, or open settings for full access.',
      CameraPermissionOutcome.unavailable =>
        'No usable camera was found on this device. Use manual student selection below.',
    };

/// Service interface isolating camera permission checks from UI widgets.
abstract interface class CameraScannerService {
  Future<CameraPermissionOutcome> checkPermission();

  Future<CameraPermissionOutcome> requestPermission();

  Future<bool> openAppSettings();
}

/// Extracts a matching student ID from a scanned QR payload.
///
/// Accepts either a raw student ID (`s-101`) or a prefixed ParentLink payload
/// (`parentlink:student:s-101`). Returns `null` if no student matches.
String? parseStudentIdFromQr(String? rawValue, List<Student> students) {
  if (rawValue == null) return null;
  final trimmed = rawValue.trim();
  if (trimmed.isEmpty) return null;

  const prefix = 'parentlink:student:';
  final candidate = trimmed.toLowerCase().startsWith(prefix)
      ? trimmed.substring(prefix.length).trim()
      : trimmed;

  for (final student in students) {
    if (student.id.toLowerCase() == candidate.toLowerCase()) {
      return student.id;
    }
  }
  return null;
}
