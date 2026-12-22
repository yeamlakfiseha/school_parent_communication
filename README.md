# ParentLink

ParentLink is a Flutter school–parent communication demo with role-based
screens for parents, teachers, school leaders and administrators.

## Setup

1. Install the course version of Flutter (3.47.7) and check `flutter doctor`.
2. Clone the repository and open a terminal in its root.
3. Run `flutter pub get`.
4. Run `flutter analyze --fatal-infos` and `flutter test`.
5. Run `flutter run` on a configured device or emulator.

The repository may need platform runner files for your target. Generate them
locally with `flutter create --platforms=android .` for Android, or substitute
the required platform. Review generated changes before committing.

For the in-memory demo, choose a sample account or enter
`parent@parentlink.test`, `teacher@parentlink.test`,
`leader@parentlink.test` or `admin@parentlink.test` with a nonempty password.
Demo sign-in is intended for local walkthroughs.

## Milestone 2 data sources

The local persistence, REST and Firebase changes are being integrated in
separate PRs. After integration, follow the selected source's configuration
and verify the provider wiring on the release commit.

- Local storage uses the application support directory and a versioned JSON
  snapshot. Verify changes by closing and reopening the app.
- REST configuration uses `USE_REST_API` and `API_BASE_URL` build defines.
  See `docs/rest-api.md` on the REST branch for the expected endpoint and
  Android emulator address.
- Firebase configuration uses build defines for the project options. See
  `docs/firebase-setup.md` on the Firebase branch for setup and rules.
  Keep private credentials out of source control.

## Testing

Run `flutter test --coverage` to generate `coverage/lcov.info`.
See [the QA report](docs/TEST_COVERAGE.md) for the recorded branch run and its
limitations. Tests using fakes do not verify live services or deployed rules.

## Release checks

Use the [release and accessibility checklist](docs/RELEASE_CHECKLIST.md).
Record verification against the exact release commit and Flutter version in
`MILESTONE.md`.
