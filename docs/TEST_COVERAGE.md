# Milestone 2 coverage

The integrated Windows working tree was tested with Flutter 3.47.7 and
Dart 3.13.5.

| Check | Actual result |
|---|---|
| `flutter --version` | Flutter 3.47.7, Dart 3.13.5 |
| `flutter pub get` | Dependencies resolved |
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test --coverage` | 117 passed, 3 skipped |
| LCOV lines | 2,599 / 3,111 (83.54%) |
| Excluding generated Dart files | 2,495 / 2,996 (83.28%) |
| REST-enabled widget suite | 4 passed |
| Express backend tests | 4 passed |
| Firebase Auth and Firestore emulators | Account, sign-in and role access checks passed |

The default suite skips two REST-enabled tests and the Firestore host smoke
check. The REST tests passed in the separate REST-enabled run. The
[Firebase emulator run](verification/firebase-emulator.log) exercised the
actual rules with authenticated and unauthenticated requests.

The raw report is [coverage/lcov.info](../coverage/lcov.info). Counts include
files emitted by LCOV. Measured coverage exceeds the 60% target. Repeat the
checks on the final main commit before tagging.
