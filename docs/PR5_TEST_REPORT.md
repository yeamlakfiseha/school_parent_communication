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

## Final evidence follow-up

The merged `main` commit `ed963a2` completed both GitHub Actions jobs
successfully. See [the run](https://github.com/yeamlakfiseha/school_parent_communication/actions/runs/52798900872).
The final milestone records 153 passing Flutter tests, 84.88% line coverage
and 11 passing backend tests. The earlier local coverage above is from the
pre-merge branch and differs by one covered line.

The `test/integration/school_loading_states_test.dart` cases cover loading,
failure and retry on parent home, child detail, teacher home, school overview,
school updates and term summary. Empty announcement and schedule tabs are
checked there. `school_data_states_test.dart` also checks an empty parent home
and recovery to a populated result. These are widget tests using a controlled
repository, and do not establish a device or live-backend result.

Firestore emulator-backed rules verification remains pending with the team.
The existing REST service uses synthetic data and is not a production
deployment. No production endpoint has been provisioned.

## Follow-up branch verification

On the follow-up branch based on `ed963a2`, Flutter 3.47.7 / Dart 3.13.5
reported the following locally after the teacher dropdown fix.

```text
flutter analyze --fatal-infos --no-pub: No issues found!
CI functional selection with --coverage: +161: All tests passed!
LCOV: 3142 / 3704 lines (84.83%)
```

The selected suite includes the eight new teacher accessibility cases. The
coverage gate remains 60%. Run GitHub Actions on the follow-up commit before
merging; the earlier successful main run applies to `ed963a2`.
