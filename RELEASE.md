# Release Notes — ParentLink v1.0.0+1

## Version

- **App version:** `1.0.0+1` (`version: 1.0.0+1` in `pubspec.yaml`, mapped to Android `versionName` and `versionCode`).
- **Flavours:** `development` (`com.parentlink.app.development`) and `production` (`com.parentlink.app`).

## Automated Tests and CI

GitHub Actions (`.github/workflows/ci.yml`) runs on pushes and pull requests to `main`:

1. **`analyze-and-test` (Flutter `3.47.7`, stable):**
   - `flutter pub get`
   - `flutter analyze --fatal-infos`
   - `flutter test --coverage` across the functional, accessibility, repository, config, QR scanner, AI summary, and integration test suites
   - Enforces a minimum **60%** LCOV line coverage gate on `coverage/lcov.info`
2. **`backend-tests` (Node `24`):**
   - `npm ci` and `npm test` in `backend/`

## Release Signing

Release builds use a keystore kept **outside** the repository (`~/parentlink.jks`, alias `parentlink`, RSA 2048-bit, 10,000-day validity) and backed up in two separate locations.

- `android/key.properties` supplies `storePassword`, `keyPassword`, `keyAlias`, and `storeFile` and is excluded from Git by `android/.gitignore`.
- `android/app/build.gradle.kts` loads `android/key.properties` into `signingConfigs.create("release")` and assigns `signingConfig = signingConfigs.getByName("release")` for `buildTypes.release`.

## Build Command

Build the signed production APK by supplying the `--dart-define` configuration from `README.md` (either REST or Firebase):

### Option A: REST backend

```sh
flutter build apk --flavor production --release \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=https://your-server.example.com
```

### Option B: Firebase

```sh
flutter build apk --flavor production --release \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=...
```

> **Note:** In `production`, `schoolDataSourceProvider` throws a `StateError` if neither Firebase nor REST (`USE_REST_API=true` with `API_BASE_URL`) is configured, preventing silent fallback to local demo storage.

## Install Check

After merging `docs/final` into `main` and building the production release APK:

1. Verify APK signature:
   `apksigner verify --print-certs build/app/outputs/flutter-apk/app-production-release.apk` (or confirm `build/app/outputs/flutter-apk/app-production-release.apk` is produced).
2. Install on a target Android device or emulator:
   `adb install -r build/app/outputs/flutter-apk/app-production-release.apk`
3. Launch **ParentLink** (`com.parentlink.app`), verify the custom app icon and launch screen appear, sign in, and confirm live data loads from the configured `--dart-define` backend.
