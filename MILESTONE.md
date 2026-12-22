# Milestone 1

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
