# QA coverage report

The verification run used Flutter 3.47.7 and Dart 3.13.5 on the QA working
tree based on `551adb4`. Package resolution used `flutter pub get --offline`
after the online attempt stalled.

| Check | Result |
|---|---|
| `flutter analyze --fatal-infos` | No issues found |
| `flutter test --coverage` | 53 tests passed |
| Lines in the emitted LCOV report | 1,992 / 2,444 (81.51%) |
| Lines excluding generated `.g.dart` and `.freezed.dart` files | 1,946 / 2,329 (83.56%) |

The raw report is in [coverage/lcov.info](../coverage/lcov.info).
Percentages count lines with a positive execution count in the emitted
report. Files absent from LCOV are not included in the denominator.

The suite covers role sign-in and navigation, teacher reports and attendance,
parent child access, messaging, leader announcements and admin accounts.
It also exercises school-data loading, empty, success, error and retry states.
The Firestore adapter uses an injected fake. Live authentication and Firebase
security rules still require integration testing. REST integration is
maintained separately.

Priorities for further coverage include the community screen and untested
admin and leadership paths. Rebuild the report with
`flutter test --coverage` after changes.
