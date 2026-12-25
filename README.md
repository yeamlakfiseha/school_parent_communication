# ParentLink

ParentLink is a Flutter school-parent communication application with parent, teacher, school-leader, and administrator flows.

## Requirements

- Flutter 3.47.7 or a compatible Flutter SDK
- Dart 3.13.5 or a compatible Dart SDK
- Network access for the first dependency resolution

## Install and run

From the repository root:

```bash
flutter pub get
flutter run
```

The default application uses in-memory repositories so the offline walkthrough and widget tests do not need a backend.

## Test and analyze

```bash
flutter analyze
flutter test
flutter test --coverage
```

The final coverage summary must be recorded in `MILESTONE.md` after the integrated Milestone 2 code is tested.

## REST service

The repository includes a runnable Express service under `server/`. Start it with:

```bash
cd server
npm install
npm start
```

It serves and persists the six school-data collections at `GET` and `POST
/api/school-data`. The default URL is `http://127.0.0.1:3000`; the Android
emulator reaches the host machine at `http://10.0.2.2:3000`. See
[`docs/rest-api.md`](docs/rest-api.md) for the contract.

The Flutter app currently keeps its offline in-memory source as the default;
the REST service is runnable independently and is the integration contract for
the remote data source.

## Firebase configuration

Firebase values are supplied at build time. Do not commit API configuration files, private keys, or service-account credentials.

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

See `docs/firebase-setup.md` for the Firestore collection and security-rule contract. A Firebase project, test accounts, representative documents, and deployed rules are required for live verification.

## Android release build

The Android runner is committed under `android/`. Build a release APK with:

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.
The checked-in Gradle setup uses debug signing for course demonstration only;
configure a production keystore before distribution.

## Privacy and accessibility

Read [`PRIVACY.md`](PRIVACY.md), [`ACCESSIBILITY.md`](ACCESSIBILITY.md), and
[`docs/ACCESSIBILITY_CHECKLIST.md`](docs/ACCESSIBILITY_CHECKLIST.md) before
using real data or distributing a build.
