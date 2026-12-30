# PR 5 functional verification

Run against the integration branch based on `b017561` with Flutter 3.47.7,
Dart 3.13.5 and Node 24.18.0 on Windows.

| Check | Result |
|---|---|
| `flutter analyze --fatal-infos --no-pub` | No issues found |
| Flutter functional test selection in `ci.yml` | 153 passed |
| LCOV line coverage | 3,145 / 3,704 lines, 84.91% |
| `npm test` in `backend` | 11 passed |

The new `test/integration` widget tests connect app navigation to the in-memory
repositories for parent records, teacher attendance, leader announcements and
administrator user creation. Existing teacher, messaging, QR scanner and AI
summary tests cover their respective screen flows with test doubles.

The loading-state tests exercise loading, failure and retry on parent home,
child detail, teacher home, school overview, school updates and term summary.
The school updates tests also cover empty announcement and schedule tabs.

These are local functional results. GitHub Actions must run on the PR commit.
Firestore rules verification remains outstanding. The REST backend is still a
synthetic-data demo, and no production URL has been provisioned.
