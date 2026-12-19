# AI usage disclosure — Milestone 1

## Tools used

| Tool | Version / model | Used for |
|---|---|---|
| Claude | Claude (exact model version not recorded) | Drafting and editing `PROPOSAL.md`, Milestone 1 screens, in-memory repositories/providers, tests, and draft docs. |
| ChatGPT | GPT-6 | Drafted and adapted the Flutter project structure, theme, role-aware router, auth/student models and repositories, and initial login screen (PR #3). |
| Antigravity | Gemini 4 Hydrogen (High) | Code review, `studentsProvider` repository wiring, screen bug fixes, teacher/student tests, and PR #6 review fixes. |
| Antigravity | Gemini 4 Hydrogen (Medium) | Drafted and refined the messaging feature (`domain`, `data`, `presentation`), router integration for Parent/Teacher messaging & chat routes, and messaging widget tests. |
| Codex | GPT-6 | Updated milestone and AI-use documentation from local Git history, captured analyzer/test results, and prepared local parent/data-layer follow-up changes. Those code changes remain uncommitted and are excluded from the `m1` tag. |

## What was generated and where

| File / function | Member | AI-use level | What the tool produced | What we changed | How we verified it |
|---|---|---|---|---|---|
| `PROPOSAL.md` | Group | 1 | Explanations of proposal structure and concepts | The group wrote and edited the proposal independently | Proposal and sketches committed (`proposal` tag) |
| `lib/main.dart`, `lib/app.dart`, `lib/core/router/routes.dart`, `lib/features/auth/**`, `lib/features/students/**`, initial `app_router.dart`, `app_theme.dart`, and `login_screen.dart` | Yeamlak Fiseha | 2 | Review feedback on the first-written project setup, Freezed `User`/`Student`, repositories, and initial login screen | Adapted the implementation to ParentLink roles and Riverpod 3 / Freezed 4 after review | Verified on PR #3 with `flutter analyze --fatal-infos` |
| `lib/features/school_data/**`, `lib/features/students/presentation/**`, `lib/features/teacher/**`, `lib/features/users/**`, `lib/core/widgets/parent_link_widgets.dart`, `lib/features/{parent,community,leadership,admin}/presentation/**`, Milestone 1 updates to `app_router.dart` & `login_screen.dart`, `test/**` | Tamirat Petros | 2 | Review feedback on the first-written school records, repositories, providers, walkthrough screens, and unit/widget tests | Replaced the global student list with `studentsProvider`, unnested the CSV card, fixed grade/section grouping, added a `mounted` guard after `showDatePicker`, removed duplicate messaging code in favor of PR #8, and added teacher/student tests | Code reviewed and walked through; final `flutter analyze --fatal-infos` and `flutter test` rerun pending on `main` after merge |
| `lib/features/messaging/**`, messaging route wiring (`routes.dart`, `app_router.dart`), and `test/messaging_test.dart` | Surafel Kassa | 2 | Review feedback on the first-written messaging models, repository/controller, screens, route integration, and widget tests | Aligned `Conversation`/`ChatMessage` with `PROPOSAL.md` (`parentId`, `teacherId`, `studentId`, `receiverId`, `content`, `isRead`, `createdAt`), scoped threads per signed-in user ID, fixed `senderId` bubble alignment and `Read`/`Sent` labels, and merged `main` | `flutter analyze --fatal-infos` passed (0 issues) and `flutter test` passed (14/14) on the integrated `feature/messaging` branch |
| `wakgari/features/parent/**`, `wakgari/main.dart`, and `wakgari/test/**` (PR #9) | Wakgari Eshetu | 2 | Review-level work on parent home/child-detail screens, parent data providers, domain summaries, widgets, and tests | PR #9 is merged. The existing disclosure does not record which AI tools were used or how the implementation was adapted; confirm those details with Wakgari. | Per-feature analyzer/test results were not recorded in this disclosure. Whole-project checks on the m1 source are listed in `MILESTONE.md`. |
| Local follow-up only: `lib/features/school_data/**`, `lib/features/parent/**`, shared screen/router updates, provider tests, `MILESTONE.md`, and `AI_USAGE.md` | Codex (assistant) | 2 | Review feedback on the first-written async school-data repository/provider, loading/error states, parent-screen integration, relocated tests, and documentation | Changes were made at the user's request; source edits remain uncommitted and are not part of the `m1` tag. | Dart formatting was applied. These local code changes have not been analyzed or tested. The `m1` verification results apply to the tagged source revision only. |

## Which tasks did we do without an assistant first?

None — all Milestone 1 code and tests were drafted with AI assistance and reviewed/verified before submission.

## Problems found in AI output

- Replaced deprecated dropdown `value` parameters with `initialValue`.
- Moved sample students from a global list in `in_memory_school_repository.dart` into `InMemoryStudentRepository` and `studentsProvider`.
- Unnested the `"Import CSV text"` card from inside `"Add a user"` in `ManageUsersScreen`.
- Updated `teacher_screens_test.dart` to wait for the floating `SnackBar` before tapping `"Save report"` a second time.
- Added an `if (!mounted) return;` check after `await showDatePicker` in `PostAnnouncementScreen`.
- Messaging review fixes: replaced `senderId != contact.id` with `senderId == currentUserId`, scoped seeded threads per auth user ID, aligned `Conversation`/`ChatMessage` with `PROPOSAL.md` (`parentId`, `teacherId`, `studentId`, `receiverId`, `content`, `isRead`, `createdAt`), and fixed the relative `user.dart` import in `contact_avatar.dart`.

## Individual declaration

Each member completes one row. List the files you can explain, including the ones an assistant helped with.

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Tamirat Petros | `lib/features/school_data/**`, `lib/features/students/**`, `lib/features/teacher/**`, `lib/features/users/**`, `lib/core/widgets/parent_link_widgets.dart` | yes | Tamirat Petros |
| Yeamlak Fiseha | `lib/main.dart`, `lib/app.dart`, `lib/core/**`, `lib/features/auth/**`, `lib/features/students/**`, initial `lib/features/school_data/**`, and project setup files in PRs #1–#5 and #7 | Pending Yeamlak confirmation | Pending Yeamlak signature |
| Surafel Kassa | `lib/features/messaging/**`, `lib/core/router/routes.dart`, `lib/core/router/app_router.dart`, `test/messaging_test.dart` | yes | Surafel Kassa |
| Wakgari Eshetu | `wakgari/features/parent/**`, `wakgari/main.dart`, `wakgari/test/**` (PR #9) | Pending Wakgari confirmation | Pending Wakgari signature |

Date: 19 December 2026
