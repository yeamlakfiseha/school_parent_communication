import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/permission_handler_camera_service.dart';
import '../domain/camera_scanner_service.dart';

/// Signature for building the live QR camera preview widget.
typedef QrPreviewBuilder = Widget Function(
  BuildContext context,
  void Function(String rawValue) onCodeDetected,
);

/// Override in tests with a fake [CameraScannerService].
final cameraScannerServiceProvider = Provider<CameraScannerService>(
  (ref) => const PermissionHandlerCameraService(),
);

/// Override in tests to avoid creating a native platform camera view.
final qrPreviewBuilderProvider = Provider<QrPreviewBuilder>(
  (ref) => (context, onCodeDetected) => MobileScanner(
    onDetect: (capture) {
      for (final barcode in capture.barcodes) {
        final raw = barcode.rawValue;
        if (raw != null && raw.trim().isNotEmpty) {
          onCodeDetected(raw);
          break;
        }
      }
    },
  ),
);
