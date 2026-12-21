# Milestone 1 — final review draft

## Delivered on `main`

- Added role-aware navigation for all 12 destinations in `PROPOSAL.md` and the login flow.
- Added Freezed models and in-memory data/repository providers for users, students, attendance, grades, behavior, check-in/out, announcements, schedule and messaging.
- Merged PRs #1–#9 into `main` using merge commits. PR #9 adds Wakgari's parent home and child-detail work under `wakgari/`.
- Added unit and widget tests under `test/` for school data, students, navigation, teacher workflows and messaging.

## Incomplete or limited

- On the tagged source revision, Wakgari's parent screens are still a second codebase under `wakgari/`, with a parent-only `main.dart` and tests outside `test/`. The app router still uses the older `lib/features/parent/presentation/parent_screens.dart` home/detail implementation.
- `SchoolRepository.loadInitialData()` is synchronous on the tagged source revision. Firebase, REST, local persistence, notifications and CSV file import are not implemented.
- QR check-in is a student-selection demo; it does not use the camera or read a QR code. The term summary is generated from sample data and does not call an AI service.
- The self-score and individual declarations below still need confirmation from the group. Member signatures and personal yes/no declarations are left for each member to complete.
- Local follow-up edits for the async repository and parent integration are present in the working tree, but are **not included** in the `m1` tag.

## Pull requests and review record

The local `main` history confirms these merged PRs. Submitted GitHub review records could not be checked from this terminal, so review credit remains unverified and should be confirmed on GitHub.

| Member | Merged PRs authored | Submitted reviews verified locally |
|---|---|---|
| Tamirat Petros (`Tamirat-Petros`) | [#6](https://github.com/yeamlakfiseha/school_parent_communication/pull/6) | Not verified; confirm on GitHub |
| Yeamlak Fiseha (`yeamlakfiseha-ui`) | [#1](https://github.com/yeamlakfiseha/school_parent_communication/pull/1), [#2](https://github.com/yeamlakfiseha/school_parent_communication/pull/2), [#3](https://github.com/yeamlakfiseha/school_parent_communication/pull/3), [#4](https://github.com/yeamlakfiseha/school_parent_communication/pull/4) (revert of #3), [#5](https://github.com/yeamlakfiseha/school_parent_communication/pull/5) (re-revert of #3), [#7](https://github.com/yeamlakfiseha/school_parent_communication/pull/7) | Not verified; confirm on GitHub |
| Surafel Kassa (`Surafel750`) | [#8](https://github.com/yeamlakfiseha/school_parent_communication/pull/8) | Not verified; confirm on GitHub |
| Wakgari Eshetu (`Wakgari-Eshetu`) | [#9](https://github.com/yeamlakfiseha/school_parent_communication/pull/9) | Not verified; confirm on GitHub |

## Draft self-score — confirm with the group

| Criterion | Draft score | Evidence |
|---|---:|---|
| All proposed screens present and navigable (3) | 3/3 | All 12 destinations are routed; the newer parent screens are present as a separate demo under `wakgari/`. |
| Feature-first structure; state in providers, not widgets (2) | 1.5/2 | Repositories and Riverpod providers hold shared state. Some derived view logic remains in screens, and parent work is not yet integrated into `lib/features/parent/`. |
| Tests present; analyzer and tests clean (1) | 1/1 | Analyzer clean and all tests pass on Flutter 3.47.7 on `main` |
| Repository hygiene (1) | Pending group confirmation | PRs #1–#9 are merged with merge commits in local history; peer-review records could not be confirmed here. |
| Individual oral check (3) | 0/3 pending | Instructor results are not available. |
| **Total (10)** | **5.5/10 so far** | **Review records, repository-hygiene score and oral checks remain to be confirmed.** |

## Before Milestone 2

Integrate Wakgari's parent screens into `lib/features/parent/`, remove the parent-only entrypoint, move the tests under `test/`, and make `SchoolRepository` asynchronous before building REST support on these screens. Those follow-up edits exist locally but are excluded from the `m1` tag.

## Verification output

Verified on main at 3c9be5c with Flutter 3.47.7, Dart 3.13.5. After online package resolution stalled, dependencies were resolved with `flutter pub get --offline`.

```text
No issues found! (ran in 21.4s)
00:15 +43: All tests passed!
```

## Git author identity

Tamirat Petros's commits use `tamiratpetros22@gmail.com`. The Git identity is set for future commits, and old history is unchanged.
