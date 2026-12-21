# ParentLink

ParentLink is a Flutter school–parent communication demo with role-based
screens for parents, teachers, school leaders and administrators.

## Setup

1. Install Flutter **3.47.7** (Dart **3.13.5**) and put its `bin` directory on
   your PATH. Check `flutter --version` and `flutter doctor`.
2. Clone this repository and open a terminal in its root.
3. Run `flutter pub get`.
4. Run `flutter analyze --fatal-infos` and `flutter test`.

## Run the demo

The repository does not include platform runner directories. To run on the
web, generate the web runner in your local checkout with
`flutter create --platforms=web .`, then run `flutter run -d chrome` with
Chrome installed. Review the generated changes before committing anything.
For other targets, generate the corresponding runner and follow the platform
setup reported by `flutter doctor`.

Sign in with a demo email such as `parent@parentlink.test`,
`teacher@parentlink.test`, `leader@parentlink.test` or
`admin@parentlink.test` and any nonempty password. The demo uses in-memory
data and resets on restart. It does not provide production authentication.

## Testing

Run `flutter test --coverage` to produce `coverage/lcov.info`. See
[`docs/TEST_COVERAGE.md`](docs/TEST_COVERAGE.md) for the recorded summary.
Tests use local data and injected fakes. They do not contact live services.

## Remote school data

`FirebaseSchoolRepository` accepts a callback that reads a Firestore
document using the application's authenticated client. It decodes a
document with list fields `attendance`, `grades`,
`behaviorReports`, `checkInOut`, `announcements` and `schedule`.
Records use the JSON formats defined by the models in
`lib/features/school_data/domain/school_record.dart`.
The Firestore reader must convert SDK timestamp values to ISO 8601 strings
before returning the document.

The adapter is not wired into the demo. A deployment must supply the
authenticated Firestore client, configure its backend and access rules, and
verify it in a separate integration environment. A missing Firestore document
yields empty data. Invalid documents surface as errors. REST integration and
its tests are maintained separately.

## Release checks

Use [`docs/RELEASE_CHECKLIST.md`](docs/RELEASE_CHECKLIST.md) before release.
Record verification against the exact commit and Flutter version in
`MILESTONE.md`.
