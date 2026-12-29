import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:firebase_core/firebase_core.dart';

import '../config/app_flavor.dart';

/// Environment-based Firebase configuration so secrets and API keys are never
/// committed to source control.
class FirebaseConfig {
  const FirebaseConfig({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    this.authDomain,
    this.storageBucket,
  });

  factory FirebaseConfig.fromEnvironment() => const FirebaseConfig(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  );

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String? authDomain;
  final String? storageBucket;

  bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  FirebaseOptions toFirebaseOptions() => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    authDomain: authDomain?.isNotEmpty == true ? authDomain : null,
    storageBucket: storageBucket?.isNotEmpty == true ? storageBucket : null,
  );
}

/// Initializes Firebase when environment options are provided; returns `false`
/// in local demo/test mode or if initialization fails so non-Firebase sources
/// remain usable.
///
/// When [flavor] (or [currentAppFlavor]) uses emulators (`dev`), Auth and
/// Firestore are pointed at the local Firebase emulators instead of live
/// endpoints.
Future<bool> initializeFirebaseIfConfigured({
  FirebaseConfig? config,
  AppFlavor? flavor,
  FirebaseEmulatorConfig? emulatorConfig,
}) async {
  final resolved = config ?? FirebaseConfig.fromEnvironment();
  if (!resolved.isConfigured) {
    return false;
  }
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: resolved.toFirebaseOptions());
    }
    final activeFlavor = flavor ?? currentAppFlavor;
    if (activeFlavor.useEmulators) {
      final emulators =
          emulatorConfig ?? FirebaseEmulatorConfig.fromEnvironment();
      FirebaseFirestore.instance.useFirestoreEmulator(
        emulators.host,
        emulators.firestorePort,
      );
      await fb_auth.FirebaseAuth.instance.useAuthEmulator(
        emulators.host,
        emulators.authPort,
      );
    }
    return true;
  } on Object {
    return false;
  }
}
