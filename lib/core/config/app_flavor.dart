import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Build flavour controlling whether the app targets local emulators and the
/// test server (`development`) or real endpoints (`production`).
enum AppFlavor {
  development,
  production;

  bool get isDevelopment => this == AppFlavor.development;
  bool get isProduction => this == AppFlavor.production;
  bool get useEmulators => isDevelopment;
}

const String _envFlavor = String.fromEnvironment('APP_FLAVOR');
const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');
const String _envEmulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
);
const int _envFirestoreEmulatorPort = int.fromEnvironment(
  'FIRESTORE_EMULATOR_PORT',
  defaultValue: 8080,
);
const int _envAuthEmulatorPort = int.fromEnvironment(
  'AUTH_EMULATOR_PORT',
  defaultValue: 9099,
);

/// Production REST endpoint. Intentionally empty until a hosted server URL
/// is configured or passed via `--dart-define=API_BASE_URL=...`.
const String productionApiBaseUrl = '';

/// Resolves the active [AppFlavor] from `--flavor` (`appFlavor`),
/// `--dart-define=APP_FLAVOR=...`, or an explicit [flavorName] for tests.
///
/// Defaults to [AppFlavor.development] when no flavour is specified so local
/// runs and widget tests never target production endpoints by accident.
AppFlavor resolveAppFlavor({String? flavorName}) {
  final raw = (flavorName ?? appFlavor ?? _envFlavor).trim().toLowerCase();
  if (raw.isEmpty) return AppFlavor.development;
  return switch (raw) {
    'development' => AppFlavor.development,
    'production' => AppFlavor.production,
    _ => throw ArgumentError.value(
      raw,
      'flavorName',
      'Unsupported flavour. Expected "development" or "production".',
    ),
  };
}

/// Active flavour for the current build.
AppFlavor get currentAppFlavor => resolveAppFlavor();

/// Host address used to reach local emulators and the local test server.
String resolveLocalHost({String? overrideHost, bool? isAndroid}) {
  final explicit = (overrideHost ?? _envEmulatorHost).trim();
  if (explicit.isNotEmpty) return explicit;
  final android =
      isAndroid ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);
  return android ? '10.0.2.2' : '127.0.0.1';
}

/// Resolves the REST API base URL for [flavor].
///
/// An explicit `API_BASE_URL` dart-define (or [overrideUrl]) always wins;
/// otherwise `development` selects the local test server and `production`
/// returns [productionApiBaseUrl].
String resolveApiBaseUrl({
  AppFlavor? flavor,
  String? overrideUrl,
  bool? isAndroid,
}) {
  final explicit = (overrideUrl ?? _envApiBaseUrl).trim();
  if (explicit.isNotEmpty) return explicit;
  final resolvedFlavor = flavor ?? currentAppFlavor;
  if (resolvedFlavor.isProduction) return productionApiBaseUrl;
  final host = resolveLocalHost(isAndroid: isAndroid);
  return 'http://$host:3000';
}

/// Firebase emulator host and ports used when [AppFlavor.useEmulators] is true.
class FirebaseEmulatorConfig {
  const FirebaseEmulatorConfig({
    required this.host,
    this.firestorePort = 8080,
    this.authPort = 9099,
  });

  factory FirebaseEmulatorConfig.fromEnvironment({bool? isAndroid}) =>
      FirebaseEmulatorConfig(
        host: resolveLocalHost(isAndroid: isAndroid),
        firestorePort: _envFirestoreEmulatorPort,
        authPort: _envAuthEmulatorPort,
      );

  final String host;
  final int firestorePort;
  final int authPort;
}
