# ParentLink

ParentLink is a Flutter school–parent communication demo with role-based
screens for parents, teachers, school leaders and administrators.

## Features

- **Parent:** sign in, see only linked children, open child detail tabs
  (attendance, grades, behavior, check-in/out), read announcements and the
  school schedule, and message the teacher.
- **Parent AI term summary (story 8):** generate a plain-language summary
  through our own server, with explicit consent and disclosure, a review and
  confirm step, and clear slow, refused, wrong and unavailable states. A local
  template summary is always available without AI. See [AI_FEATURE.md](AI_FEATURE.md).
- **Teacher:** class list and attendance marking, camera QR check-in/check-out
  with permission handling and manual fallback, grade and behavior entry, and
  messages.
- **School leader:** school overview reports by class and ability to post
  announcements and schedule items.
- **App administrator:** workspace status and user management.
- **Data and services:** Firebase Auth and Firestore repositories, REST school
  data through a shared `ApiClient`, a local JSON snapshot for offline demo
  use, and an Express/SQLite demo backend. Role checks, loading, empty, error
  and retry states are covered by automated tests.

## Screenshots

Screenshots below were captured from a development-flavour build on Android 13
(TECNO KJ6) using fictional demo records. See `docs/screenshots/` for the
image files.

| Login | Parent home (child status) | Teacher attendance | QR check-in |
|---|---|---|---|
| ![Login](docs/screenshots/login.png) | ![Parent home](docs/screenshots/parent-home.png) | ![Teacher attendance](docs/screenshots/teacher-attendance.png) | ![QR check-in](docs/screenshots/qr-check-in.png) |

| AI term summary | School announcements |
|---|---|
| ![AI term summary](docs/screenshots/ai-term-summary.png) | ![School announcements](docs/screenshots/announcements.png) |


## Architecture

```mermaid
flowchart TD
  subgraph Phone["Flutter app (Android first)"]
    UI["Screens and widgets"]
    State["Riverpod providers"]
    Contracts["SchoolRepository and TermSummaryService interfaces"]
    Local[("Local JSON snapshot")]
    Fake["FakeTermSummaryService (tests)"]
  end

  subgraph Firebase["Firebase"]
    Auth["Firebase Auth"]
    Firestore[("Cloud Firestore")]
  end

  subgraph Server["Express REST backend (our server)"]
    DataApi["GET/POST /api/school-data"]
    SummaryApi["POST /api/term-summary"]
    Db[("SQLite demo database")]
    AiClient["Server-side AI client"]
  end

  Provider["Hosted AI provider (for example Gemini)"]

  UI --> State
  State --> Contracts
  Contracts --> Local
  Contracts --> Firestore
  State --> Auth
  Contracts --> DataApi
  DataApi --> Db
  Contracts --> SummaryApi
  SummaryApi --> AiClient
  AiClient --> Provider
  State -. tests .-> Fake
```

The AI provider key exists only on the server (`GEMINI_API_KEY` in the server
environment). It is never in the Flutter app, Dart defines or the repository.
The app sends anonymous school records to `/api/term-summary`; the server adds
the key and calls the AI provider. See [AI_FEATURE.md](AI_FEATURE.md) for the
full data, consent and error flow.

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
| `development` | `com.parentlink.app.development` | Firebase emulators (`10.0.2.2:9099` auth, `10.0.2.2:8080` Firestore) and the local REST test server (`http://10.0.2.2:3000`, with `USE_REST_API` enabled by default). Cleartext HTTP is allowed only in this flavour. |
| `production` | `com.parentlink.app` | Real Firebase project and hosted REST endpoint supplied via `--dart-define` flags. No emulator or test-server defaults, no hardcoded production URL, and no silent fallback to local storage. |

The selected flavour is passed to Dart via `--flavor` (`appFlavor`) or
`--dart-define=APP_FLAVOR=...` and resolved by
`lib/core/config/app_flavor.dart`. In `production`, either Firebase or REST
(`USE_REST_API=true` with `API_BASE_URL`) must be configured; otherwise
`schoolDataSourceProvider` throws a `StateError` instead of silently falling
back to local storage.

Start the local test server for `development` with `cd backend`, `npm ci`,
`npm start`, then run:

```sh
flutter run --flavor development
```

### Run on a physical Android phone over USB

The development defaults use `10.0.2.2`, which is reserved for the Android
emulator. For a physical Android phone, enable USB debugging, connect and
authorize the phone, install backend dependencies once, then run:

```sh
cd backend
npm ci
cd ..
tool/run_phone.sh
```

`tool/run_phone.sh` starts the synthetic backend on loopback, runs
`adb reverse tcp:3000 tcp:3000`, and launches the development flavour with
`http://127.0.0.1:3000`. It does not expose the unauthenticated demo backend to
the local network. Stop the app with `q` or `Ctrl+C`; the script removes the
USB port forwarding and stops the temporary backend.

For wireless testing, keep the backend on a trusted private network only:

```sh
cd backend
HOST=0.0.0.0 npm start
```

Then run Flutter with the computer's LAN address:

```sh
flutter run --flavor development \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:3000
```

To turn on the real AI summary locally, set `GEMINI_API_KEY` in the backend
shell before `npm start`. Without a key the backend answers `503` and the app
offers the local template summary. See [AI_FEATURE.md](AI_FEATURE.md).

For `production`, pass your real Firebase or REST configuration (then open the
built app and verify data loads), for example:

```sh
flutter run --flavor production \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=https://your-server.example.com
```

Or with Firebase:

```sh
flutter run --flavor production \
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
- **REST** uses GET and POST `/api/school-data` plus POST `/api/term-summary`.
  Start the local Express and SQLite demo with `cd backend`, `npm ci`,
  `npm start`. See [backend setup](backend/README.md) and
  [REST details](docs/rest-api.md). On Android, use a backend URL reachable
  from the device. Local HTTP may be restricted by the platform.
- **Firebase** uses Authentication and Cloud Firestore. Supply project
  options through Dart defines. See [Firebase setup](docs/firebase-setup.md)
  for emulator configuration, collections and rules.

The local REST server uses synthetic data and has no authentication. Keep it
on loopback. Firebase requires a configured project or emulators.

## Verification

See [coverage](docs/TEST_COVERAGE.md), [release checks](docs/RELEASE_CHECKLIST.md)
and [milestone evidence](MILESTONE.md). The Firebase emulator and live REST
checks are recorded separately from the Flutter fake-based tests.

## Architecture

ParentLink uses a feature-first layout (`lib/core/` and `lib/features/<feature>/{domain,data,presentation}/`) with Riverpod providers, `go_router` navigation, Freezed immutable models, and repository/service interfaces:

```mermaid
flowchart TD
    UI["Role Screens (Parent, Teacher, Leader, Admin)"] --> Providers["Riverpod Providers (State & DI)"]
    Providers --> RepoIfaces["Repository & Service Interfaces"]
    RepoIfaces --> Local["Local JSON Snapshot"]
    RepoIfaces --> Rest["REST Client -> Express / SQLite Backend"]
    RepoIfaces --> Firebase["Firebase Auth & Cloud Firestore"]
    RepoIfaces --> Camera["On-Device Camera (mobile_scanner)"]
    Rest --> Gemini["Server-Side Gemini AI Summary"]
```

## Screenshots

*(Real app screenshots to be added by Wakgari before final tag.)*

Run the AI summary tests with:

```sh
flutter test test/features/ai_summary
```
