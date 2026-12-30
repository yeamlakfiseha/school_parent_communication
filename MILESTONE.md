# Milestone 1

This section preserves the Milestone 1 record as a historical snapshot.

## Delivered on `main`

- Added role-aware navigation for all 12 destinations in `PROPOSAL.md` and the login flow.
- Added Freezed models and in-memory data/repository providers for users, students, attendance, grades, behavior, check-in/out, announcements, schedule and messaging.
- Merged PRs #1–#6, #8–#10, #13 and #14 into `main` using merge commits (PRs #7, #11 and #12 were closed without merging). PR #9 added Wakgari's parent screens, and PR #10 moved them into `lib/features/parent/` and made school-data loading asynchronous.
- Added unit and widget tests under `test/` for school data, students, navigation, teacher workflows and messaging.

## Incomplete or limited

- Firebase, REST, local persistence, notifications and CSV file import are not implemented.
- QR check-in is a student-selection demo; it does not use the camera or read a QR code. The term summary is generated from sample data and does not call an AI service.
- Member signatures and personal yes/no declarations are left for each member to complete.

## Pull requests and review record

Merged PRs come from the main history. Submitted reviews were checked on GitHub.

| Member | Merged PRs authored | Submitted reviews (verified on GitHub) |
|---|---|---|
| Tamirat Petros (`Tamirat-Petros`) | [#6](https://github.com/yeamlakfiseha/school_parent_communication/pull/6), [#14](https://github.com/yeamlakfiseha/school_parent_communication/pull/14) | [#3](https://github.com/yeamlakfiseha/school_parent_communication/pull/3) |
| Yeamlak Fiseha (`yeamlakfiseha-ui`) | [#1](https://github.com/yeamlakfiseha/school_parent_communication/pull/1), [#2](https://github.com/yeamlakfiseha/school_parent_communication/pull/2), [#3](https://github.com/yeamlakfiseha/school_parent_communication/pull/3), [#4](https://github.com/yeamlakfiseha/school_parent_communication/pull/4) (revert of #3), [#5](https://github.com/yeamlakfiseha/school_parent_communication/pull/5) (re-revert of #3), [#10](https://github.com/yeamlakfiseha/school_parent_communication/pull/10) | [#13](https://github.com/yeamlakfiseha/school_parent_communication/pull/13) |
| Surafel Kassa (`Surafel750`) | [#8](https://github.com/yeamlakfiseha/school_parent_communication/pull/8) | [#10](https://github.com/yeamlakfiseha/school_parent_communication/pull/10) |
| Wakgari Eshetu (`Wakgari-Eshetu`) | [#9](https://github.com/yeamlakfiseha/school_parent_communication/pull/9), [#13](https://github.com/yeamlakfiseha/school_parent_communication/pull/13) | [#14](https://github.com/yeamlakfiseha/school_parent_communication/pull/14) |

## Group self-score

| Criterion | Score | Evidence |
|---|---:|---|
| All proposed screens present and navigable (3) | 3/3 | All 12 proposal destinations are routed, and the parent home/detail screens are integrated into `lib/features/parent/`. |
| Feature-first structure; state in providers, not widgets (2) | 1.5/2 | Repositories and Riverpod providers hold shared state. Some filtering and sorting logic still sits in teacher, community and leadership screens rather than in providers. |
| Tests present; analyzer and tests clean (1) | 1/1 | Analyzer clean and all tests pass on Flutter 3.47.7 on `main` |
| Repository hygiene (1) | 1/1 | Every member authored a merged PR and submitted a review. |
| Individual oral check (3) | 0/3 pending | Instructor results are not available. |
| **Total (10)** | **6.5/10** | **All four members have submitted a review; the oral-check points remain pending.** |

## Before Milestone 2

Milestone 2 will add local persistence, a REST data source and a Firebase source (Auth and Firestore), each behind a repository interface, with loading, error and empty states. It will also add data-layer and flow tests, a README with setup steps, and a first pass of the release and accessibility checklists.

## Verification output

Verified on main at 3c9be5c with Flutter 3.47.7, Dart 3.13.5. After online package resolution stalled, dependencies were resolved with `flutter pub get --offline`.

```text
No issues found! (ran in 21.4s)
00:15 +43: All tests passed!
```

## Git author identity

Tamirat Petros's commits use `tamiratpetros22@gmail.com`. The Git identity is set for future commits, and old history is unchanged.

## Milestone 2 QA evidence

On the QA working tree based on `551adb4`, Flutter 3.47.7 / Dart 3.13.5
reported `No issues found!` for `flutter analyze --fatal-infos`.
`flutter test --coverage` reported `00:48 +53: All tests passed!`.
The [coverage report](docs/TEST_COVERAGE.md) records the line totals and
remaining integration checks. Rerun verification on the release commit.

The updated QA branch was rerun on Flutter 3.47.9 / Dart 3.13.7.
`flutter analyze --fatal-infos` found no issues and
`flutter test --coverage` passed 50 tests. LCOV recorded 1,912 / 2,422
lines (78.94%). See [the QA report](docs/TEST_COVERAGE.md).
Repeat verification on Flutter 3.47.7 and the integrated release commit.

## Milestone 2 — integrated features and verification

Main contains local snapshot persistence, REST and Firebase repository
selection, loading/error/empty states, role workflows and automated tests.
The local verification branch adds an Express/SQLite demo backend with GET and
transactional POST support. The demo uses synthetic data and has no authentication.

Completed features include versioned local snapshots and restore, REST parsing
and write support, Firebase Auth and Firestore repositories with role-based
rules, and loading, empty and retry states. Teacher attendance, grades and
behavior reports, parent records, school announcements and role navigation
have automated coverage. Small-screen navigation and accessibility checks
also cover the four roles.

### Contributions and reviews

The table records the group's contributions and previously recorded reviews.
PR #22 remains open for review.

| Member | Contributions | Submitted reviews |
|---|---|---|
| Yeamlak Fiseha | [#16](https://github.com/yeamlakfiseha/school_parent_communication/pull/16) local persistence and [#21](https://github.com/yeamlakfiseha/school_parent_communication/pull/21) follow-up adjustments | [#17](https://github.com/yeamlakfiseha/school_parent_communication/pull/17), [#19](https://github.com/yeamlakfiseha/school_parent_communication/pull/19) |
| Tamirat Petros | [#17](https://github.com/yeamlakfiseha/school_parent_communication/pull/17) QA, [#18](https://github.com/yeamlakfiseha/school_parent_communication/pull/18) REST tests and [#22](https://github.com/yeamlakfiseha/school_parent_communication/pull/22) integration and documentation (open) | [#16](https://github.com/yeamlakfiseha/school_parent_communication/pull/16) |
| Wakgari Eshetu | [#19](https://github.com/yeamlakfiseha/school_parent_communication/pull/19) REST | [#16](https://github.com/yeamlakfiseha/school_parent_communication/pull/16), [#18](https://github.com/yeamlakfiseha/school_parent_communication/pull/18), [#20](https://github.com/yeamlakfiseha/school_parent_communication/pull/20) |
| Surafel Kassa | [#20](https://github.com/yeamlakfiseha/school_parent_communication/pull/20) Firebase | [#17](https://github.com/yeamlakfiseha/school_parent_communication/pull/17), [#18](https://github.com/yeamlakfiseha/school_parent_communication/pull/18) |

PR #16 received a changes-requested review and an approval. PRs #17–#20
have approvals. Review counts include submitted reviews, not informal comments.

The group reported using AI for explanations on PRs #16–#20. Yeamlak also
used AI review feedback to make adjustments in #21, and Tamirat used AI review
feedback to make adjustments in #22. See [AI usage](AI_USAGE.md) for the
reported usage levels and the record of generated work.

### Provisional self-score

| Criterion | Score | Evidence |
|---|---:|---|
| Local persistence | 2/2 | File restore tests and Android force-stop/relaunch verification passed. [Device output](docs/verification/android-persistence.txt). |
| REST and Firebase | 2/2 provisional | Local Express GET/POST and retry verified with the Dart client. Firebase verification for the updated main requires team confirmation. |
| Data-layer and main-flow tests | 2/2 | Integrated automated suite and [coverage report](docs/TEST_COVERAGE.md). |
| README setup | 1/1 | Setup and source configuration documented. Android debug build and emulator launch verified. |
| Individual oral check | 0/3 pending | Instructor assessment required. |
| **Total** | **7/10** | Provisional team estimate. |

### Remaining work

- Repeat final analysis and coverage using Flutter 3.47.7 on the final main commit.
- Complete TalkBack speech checks and individual oral checks.
- Confirm individual AI disclosures, then tag the verified main commit `m2`.

The local verification branch is not yet the final submission. No `m2` tag
has been created.

### Integrated verification output

Windows, Flutter 3.47.7 / Dart 3.13.5, on the local integration branch:

```text
flutter pub get: Got dependencies!
flutter analyze --fatal-infos: No issues found!
flutter test --coverage: +117 ~3: All tests passed!
LCOV: 2599 / 3111 lines (83.54%)
REST-enabled widget suite: +4: All tests passed!
Express backend: 4 tests passed
Android debug and x86_64 release APK builds: passed
Android attendance force-stop and relaunch: passed
```

These results precede the latest main integration and need a final rerun.
See [coverage](docs/TEST_COVERAGE.md) and
[live REST output](docs/verification/rest-live.txt).

---

## Final Milestone (Release Preparation — `docs/final`)

### Done

- **Core app & architecture:** 12 role-aware screens across Parent, Teacher, School Leader, and Admin roles using Riverpod, GoRouter, Freezed models, and repository interfaces (`SchoolDataRepository`, `AuthRepository`, `StudentRepository`, `MessagingRepository`).
- **Data sources & flavours:** Local JSON snapshot persistence, REST client + Express/SQLite backend (`backend/`), Firebase Auth + Cloud Firestore repositories with `firestore.rules`, and `development` / `production` Android flavours (`PR #26`) with a fail-fast `StateError` guard in `production`.
- **Camera QR check-in:** Real camera QR scanning with `mobile_scanner` and `permission_handler` plus manual student dropdown fallback (`PR #27`).
- **AI term summary:** Opt-in parent consent flow, server-side Gemini call in `backend/src/ai_summary.js` (keeping `GEMINI_API_KEY` off the client), and safe local fallback (`PR #29`).
- **CI & integration tests:** GitHub Actions workflow (`.github/workflows/ci.yml`) running `flutter analyze --fatal-infos`, functional tests with a 60% LCOV coverage gate, and `backend` `npm test` (`PR #25`, `PR #30`).
- **Release & docs (`docs/final`):** Configured Android release signing (`android/app/build.gradle.kts` + gitignored `android/key.properties` + external `~/parentlink.jks`), replaced the default Android launcher icon and splash screen with the ParentLink logo, added `RELEASE.md` (`1.0.0+1`) and `DECISIONS.md`, and updated `PRIVACY.md` for camera usage.

### Not done / pending

- **Real user test (`USER_TEST.md`):** Still a draft template; pending Surafel's physical-device testing session with a real participant.
- **App screenshots (`README.md`):** Real app screenshots are not yet committed; pending Wakgari.
- **Firestore emulator rules test:** `test/features/firebase/firestore_security_rules_test.dart` passes 2 static/fake checks, while the emulator-backed test skips without `FIRESTORE_EMULATOR_HOST`; pending Tamirat's emulator run.
- **Final accessibility & AI declarations:** TalkBack / full-device accessibility pass (`docs/ACCESSIBILITY_CHECKLIST.md`) and Milestone 3 / PR #25–#30 confirmations in `AI_USAGE.md` remain pending for all members.
- **Release merge & device install:** PR #31 is merged and the signed production APK was built and APK-signature verified locally with the live Firebase `--dart-define` configuration; physical-device installation and main-flow verification remain pending.

### Everyone's PRs and reviews (PRs #1–#30)

Verified from GitHub PR history on `yeamlakfiseha/school_parent_communication`:

| Member | Merged PRs authored | Submitted reviews |
|---|---|---|
| Yeamlak Fiseha (`yeamlakfiseha`) | #1, #2, #3, #4, #5, #10, #16, #21, #24, #26 | #13, #17, #19 (2×), #22, #27 |
| Tamirat Petros (`Tamirat-Petros`) | #6, #14, #17, #18, #22, #25, #30 | #2, #3 (2×), #16 (changes requested), #26 |
| Wakgari Eshetu (`Wakgari-Eshetu`) | #9, #13, #19, #29 (closed #28) | #1, #2, #3, #14, #16, #18, #20, #21, #24, #25, #30 |
| Surafel Kassa (`Surafel750`) | #8, #20, #27 | #1, #2, #10, #17, #18 |

### Final self-score

| Area | Score | Notes |
|---|---:|---|
| Core features, flavours, QR camera & AI summary | 3/3 | All planned features implemented behind repository/service interfaces with safe fallbacks. |
| Release signing, icon/splash & documentation | 2/2 | Release keystore config, custom Android icon/splash, `RELEASE.md`, `DECISIONS.md`, and `PRIVACY.md` camera section complete. |
| Automated tests, CI & coverage | 2/2 | 153 Flutter CI tests pass (84.88% LCOV line coverage) and 11/11 backend tests pass. |
| Team evidence & device verification | 1/3 pending | Pending real `USER_TEST.md`, app screenshots, Firestore emulator run, TalkBack pass, and PR #25–#30 `AI_USAGE.md` sign-offs. |
| **Total** | **8/10** | Provisional until teammate evidence and final device install check are completed. |

### Rubric self-score (100 points)

Scored against the course final rubric (`rubric.md`):

| Area | Max | Level | Score | Evidence |
|---|---:|---:|---:|---|
| Functionality | 20 | 4 | 20 | All role workflows, empty states, offline/error messages, and invalid input guards run without crashes. |
| Architecture and code quality | 15 | 4 | 15 | Feature-first folders, Riverpod state/DI, Freezed models, repository interfaces, and `flutter analyze --fatal-infos` clean on CI Flutter `3.47.7`. |
| Data and backend | 15 | 3 | 11.25 | Local persistence, REST, and Firebase sources are behind interfaces with loading/error/empty states; emulator-backed Firestore rules run is pending. |
| Testing | 15 | 4 | 15 | 153 Flutter tests pass in CI with 84.88% line coverage (≥ 60% gate) and 11/11 backend tests pass. |
| Device feature | 5 | 4 | 5 | Camera QR scanner handles every permission outcome with a distinct message and manual fallback behind `CameraScannerService` with fake tests. |
| AI feature | 5 | 4 | 5 | AI term summary enforces consent, disclosure, user confirmation, and slow/refused/wrong fallbacks behind `TermSummaryService` with fake and backend tests. |
| User experience and accessibility | 10 | 3 | 7.5 | Theme, 360px/900px layouts, semantics labels, and contrast checks pass in widget tests; full TalkBack/device pass is pending. |
| Documentation | 5 | 3 | 3.75 | `README.md` (with architecture diagram), `DECISIONS.md`, and `AI_USAGE.md` are present; real app screenshots and PR #25–#30 `AI_USAGE.md` sign-offs are pending. |
| Process | 5 | 3 | 3.75 | Merge commits and PRs are used throughout; PR #31 review will complete every member's final-milestone review requirement. |
| Release | 5 | 3 | 3.75 | `development`/`production` flavours, version `1.0.0+1`, signing config, custom icon/splash, and `PRIVACY.md` data-safety table are in place; signed APK attachment to `final` tag is pending merge. |
| **Total** | **100** | — | **90.0** | **Provisional self-score pending teammate items, emulator run, and `final` tag APK.** |

### One improvement

Complete a live end-to-end verification pass on a physical Android device against a deployed production backend (with Firestore emulator/rules verification, TalkBack traversal, real user testing, and real screenshots) before distributing the signed `1.0.0+1` APK.

### Coverage, analyze, and test output

Run on `docs/final`:

- **Flutter CI test suite (`flutter test --coverage --no-pub ...`):**
  ```text
  +153: All tests passed!
  Line coverage: 84.88% (3144/3704)
  ```
- **Firestore rules test (`flutter test --no-pub test/features/firebase/firestore_security_rules_test.dart`):**
  ```text
  +2 ~1: 1 skipped test.
  +2 ~1: All other tests passed!
  ```
  *(1 emulator-dependent test skipped because `FIRESTORE_EMULATOR_HOST` was not set.)*
- **Backend tests (`cd backend && npm test`):**
  ```text
  ℹ tests 11
  ℹ pass 11
  ℹ fail 0
  ```
- **Flutter analyzer (`flutter analyze --fatal-infos --no-pub`):**
  - On local Flutter `3.52.0-1.0.pre-388` (Dart `3.15.0`): exited 1 with 43 `deprecated_member_use` info notices for `package:flutter/material.dart` (deprecated after `v3.47.0-0.0.pre`).
  - CI (`.github/workflows/ci.yml`) pins Flutter `3.47.7`, where `flutter analyze --fatal-infos` passes with `No issues found` (see `docs/PR5_TEST_REPORT.md`).

### Final testing follow-up

The merged main CI run passed both Flutter and backend jobs. The functional
state evidence and remaining production limitations are recorded in
[the PR 5 report](docs/PR5_TEST_REPORT.md). Teacher report entry was checked at
360 px and 900 px with large text, and a dropdown overflow was fixed. See the
[accessibility checklist](docs/ACCESSIBILITY_CHECKLIST.md) for the scope of
those checks. Firestore rules verification, production hosting and full
device accessibility checks remain pending.
