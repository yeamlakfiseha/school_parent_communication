# ParentLink

ParentLink is a Flutter school–parent communication demo with role-based
screens for parents, teachers, school leaders and administrators.

## Setup

Install Flutter 3.47.7 and run `flutter doctor`. From the repository root run
`flutter pub get`, `flutter analyze --fatal-infos` and
`flutter test --coverage`. Run `flutter run` on a configured Android device
or emulator. The Android runner is included.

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
  On Android emulator run
  `flutter run --dart-define=USE_REST_API=true --dart-define=API_BASE_URL=http://10.0.2.2:3000`.
- **Firebase** uses Authentication and Cloud Firestore. Supply project
  options through Dart defines. See [Firebase setup](docs/firebase-setup.md)
  for emulator configuration, collections and rules.

The local REST server uses synthetic data and has no authentication. Keep it
on loopback. Firebase requires a configured project or emulators.

## Verification

See [coverage](docs/TEST_COVERAGE.md), [release checks](docs/RELEASE_CHECKLIST.md)
and [milestone evidence](MILESTONE.md). The Firebase emulator and live REST
checks are recorded separately from the Flutter fake-based tests.
