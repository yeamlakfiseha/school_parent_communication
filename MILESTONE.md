# Milestone 1

## Delivered on `main`

- Added role-aware navigation for all 12 destinations in `PROPOSAL.md` and the login flow.
- Added Freezed models and in-memory data/repository providers for users, students, attendance, grades, behavior, check-in/out, announcements, schedule and messaging.
- Merged PRs #1–#6, #8–#10, #13 and #14 into `main` using merge commits (PRs #7, #11 and #12 were closed without merging). PR #9 added Wakgari's parent screens, and PR #10 moved them into `lib/features/parent/` and made school-data loading asynchronous.
- Added unit and widget tests under `test/` for school data, students, navigation, teacher workflows and messaging.

## Incomplete or limited

- Firebase, local persistence, notifications and CSV file import are not implemented.
- A runnable Express REST service now exists under `server/`; the Flutter app still defaults to in-memory data and its REST source is not wired into the current root app.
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

## Milestone 2 verification status

This section records the current evidence and open blockers. It does not replace a final Milestone 2 verification run on an integrated `main` commit.

### Completed or locally implemented

- Local persistence has a file store for IO platforms, browser `localStorage` support, JSON schema validation, atomic replacement, and focused persistence tests. A real close-and-restart run remains to be completed.
- A runnable Express service is included in `server/`, with `GET /api/school-data`, `POST /api/school-data`, a health check, and JSON-backed persistence. Start it with `cd server && npm install && npm start`.
- Firebase Auth, Firestore data sources, security rules, repository tests, and environment-based configuration exist on `origin/feat/firebase-integration`.
- The tracked root `AI_USAGE.md` exists and records Milestone 1 assistance and review history.

### Blocked or not yet proven

- The Express service is local and intentionally has no authentication or production database. A production REST user story still requires deployment, authentication, and a live smoke test.
- No Firebase project, test accounts, deployed rules, configuration values, or representative Firestore documents are available. Live Firebase authentication, permissions, network failures, and writes remain unverified.
- The Firebase, REST, and local-persistence refs are not integrated into `main`. PR #20 cannot be marked complete from the cached refs because `origin/main` does not contain the Firebase commit.
- Root `README.md`, `PRIVACY.md`, `ACCESSIBILITY.md`, release checklist, and accessibility checklist now describe the current repository. Device accessibility testing and production release checks remain open.
- Final `flutter analyze`, `flutter test --coverage`, coverage summary, Android release build, and tag verification must run on the final commit.

### Contributions and review record

The Milestone 1 contribution and review table above remains the verified historical record. Milestone 2 authorship, reviews, and merged PRs must be filled from the final GitHub history after the relevant PRs are actually merged.

### Group self-score for Milestone 2 mini-rubric

No final score is assigned yet. The live integration, final integrated test run, coverage report, and GitHub merge record are incomplete.

### Improvement before the next milestone

The team will keep the backend contract, Firebase setup, and final verification commands in the repository and require a live-service smoke test before marking a remote data source complete.
