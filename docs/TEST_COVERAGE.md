# QA coverage report

The updated QA branch was tested on Windows with Flutter 3.47.9 and Dart
3.13.7. This differs from the course's requested Flutter 3.47.7. Repeat the
checks with the course version on the final integrated commit.

| Check | Result |
|---|---|
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test --coverage` | 50 tests passed |
| Lines in the emitted LCOV report | 1,912 / 2,422 (78.94%) |
| Lines excluding generated `.g.dart` and `.freezed.dart` files | 1,912 / 2,307 (82.88%) |

The raw report is in [coverage/lcov.info](../coverage/lcov.info).
Percentages count lines with a positive execution count in the emitted
report. Files absent from LCOV are not included in the denominator.

The suite covers role navigation, school-data states, teacher and parent
workflows, messaging, and leader and administrator workflows. The sign-in
widget test checks labels and button height at a larger text scale.

These results apply to this QA branch. The Firebase and REST PRs have
separate implementations and tests. After integration, rerun coverage and
verify live services, Firestore rules and device accessibility separately.
