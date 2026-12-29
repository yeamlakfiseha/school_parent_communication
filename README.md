# ParentLink

ParentLink is a Flutter school–parent communication demo with role-based
screens for parents, teachers, school leaders and administrators.

## Setup

Install Flutter 3.47.7 and run `flutter doctor`. From the repository root run
`flutter pub get`, `flutter analyze --fatal-infos` and
`flutter test --coverage`. Run `flutter run` on a configured Android device
or emulator. The Android runner is included.

## Flavours

The Android runner defines two product flavours, each with its own unique
application ID so both can be installed side by side:

| Flavour | Application ID | Endpoints |
|---|---|---|
| `dev` | `com.parentlink.app.dev` | Firebase emulators (`10.0.2.2:9099` auth, `10.0.2.2:8080` Firestore) and the local REST test server (`http://10.0.2.2:3000`). Cleartext HTTP is allowed only in this flavour. |
| `prod` | `com.parentlink.app` | Real Firebase project and hosted REST endpoint (`https://api.parentlink.app` or `API_BASE_URL`). No emulator or test-server defaults, and no silent fallback to local storage. |

The selected flavour is passed to Dart via `--flavor` (`appFlavor`) or
`--dart-define=APP_FLAVOR=...` and resolved by
`lib/core/config/app_flavor.dart`. In `prod`, either Firebase or REST
(`USE_REST_API=true`) must be configured; otherwise `schoolDataSourceProvider`
throws a `StateError` instead of silently falling back to local storage.

Start the local test server for `dev` with `cd backend`, `npm ci`, `npm start`,
then run:

```sh
flutter run --flavor dev
```

For `prod`, pass the real endpoint configuration, for example:

```sh
flutter run --flavor prod \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=https://api.parentlink.app \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=...
```

Any flavour can override the endpoint defaults with explicit `--dart-define`
flags (`USE_REST_API`, `API_BASE_URL`, `FIREBASE_EMULATOR_HOST`).

## Data sources

The school-data provider selects Firebase when configured, REST when
`USE_REST_API=true`, and local JSON persistence otherwise. The local demo
accounts use `parent@parentlink.test`, `teacher@parentlink.test`,
`leader@parentlink.test` or `admin@parentlink.test` with a nonempty password.

- **Local** saves a versioned snapshot in application storage. Restart the
  app to restore it.
- **REST** uses GET and POST `/api/school-data`. Start the local Express and
  SQLite demo with `cd backend`, `npm ci`, `npm start`. See
  [backend setup](backend/README.md) and [REST details](docs/rest-api.md).
  On Android, use a backend URL reachable from the device. Local HTTP may be
  restricted by the platform.
- **Firebase** uses Authentication and Cloud Firestore. Supply project
  options through Dart defines. See [Firebase setup](docs/firebase-setup.md)
  for emulator configuration, collections and rules.

The local REST server uses synthetic data and has no authentication. Keep it
on loopback. Firebase requires a configured project or emulators.

## Verification

See [coverage](docs/TEST_COVERAGE.md), [release checks](docs/RELEASE_CHECKLIST.md)
and [milestone evidence](MILESTONE.md). The Firebase emulator and live REST
checks are recorded separately from the Flutter fake-based tests.
