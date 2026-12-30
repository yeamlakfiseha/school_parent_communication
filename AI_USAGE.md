# AI usage disclosure — Milestone 1

## Tools used

| Tool | Version / model | Used for |
|---|---|---|
| Claude | Claude (exact model version not recorded) | Drafting and editing `PROPOSAL.md`, Milestone 1 screens, in-memory repositories/providers, tests, and draft docs. |
| ChatGPT | GPT-6 | Drafted and adapted the Flutter project structure, theme, role-aware router, auth/student models and repositories, and initial login screen (PR #3). |
| Antigravity | Gemini 4 Hydrogen (High) | Code review, `studentsProvider` repository wiring, screen bug fixes, teacher/student tests, and PR #6 review fixes. |
| Antigravity | Gemini 4 Hydrogen (Medium) | Drafted and refined the messaging feature (`domain`, `data`, `presentation`), router integration for Parent/Teacher messaging & chat routes, and messaging widget tests. Also drafted the parent home and child detail screens, parent providers, domain rules and parent tests (Wakgari Eshetu). |
| Codex | GPT-6 | Updated milestone and AI-use documentation from local Git history, captured analyzer/test results, and prepared local parent/data-layer follow-up changes. Those code changes remain uncommitted and are excluded from the `m1` tag. |

## What was generated and where

| File / function | Member | AI-use level | What the tool produced | What we changed | How we verified it |
|---|---|---|---|---|---|
| `PROPOSAL.md` | Group | 1 | Explanations of proposal structure and concepts | The group wrote and edited the proposal independently | Proposal and sketches committed (`proposal` tag) |
| `lib/main.dart`, `lib/app.dart`, `lib/core/router/routes.dart`, `lib/features/auth/**`, `lib/features/students/**`, initial `app_router.dart`, `app_theme.dart`, and `login_screen.dart` | Yeamlak Fiseha | 2 | Review feedback on the first-written project setup, Freezed `User`/`Student`, repositories, and initial login screen | Adapted the implementation to ParentLink roles and Riverpod 3 / Freezed 4 after review | Verified on PR #3 with `flutter analyze --fatal-infos` |
| `lib/features/school_data/**`, `lib/features/students/presentation/**`, `lib/features/teacher/**`, `lib/features/users/**`, `lib/core/widgets/parent_link_widgets.dart`, `lib/features/{parent,community,leadership,admin}/presentation/**`, Milestone 1 updates to `app_router.dart` & `login_screen.dart`, `test/**` | Tamirat Petros | 2 | Review feedback on the first-written school records, repositories, providers, walkthrough screens, and unit/widget tests | Replaced the global student list with `studentsProvider`, unnested the CSV card, fixed grade/section grouping, added a `mounted` guard after `showDatePicker`, removed duplicate messaging code in favor of PR #8, and added teacher/student tests | Code reviewed and walked through; final `flutter analyze --fatal-infos` and `flutter test` rerun pending on `main` after merge |
| `lib/features/messaging/**`, messaging route wiring (`routes.dart`, `app_router.dart`), and `test/messaging_test.dart` | Surafel Kassa | 2 | Review feedback on the first-written messaging models, repository/controller, screens, route integration, and widget tests | Aligned `Conversation`/`ChatMessage` with `PROPOSAL.md` (`parentId`, `teacherId`, `studentId`, `receiverId`, `content`, `isRead`, `createdAt`), scoped threads per signed-in user ID, fixed `senderId` bubble alignment and `Read`/`Sent` labels, and merged `main` | `flutter analyze --fatal-infos` passed (0 issues) and `flutter test` passed (14/14) on the integrated `feature/messaging` branch |
| `lib/features/parent/**`, `test/features/parent/**` | Wakgari Eshetu | 2 | Antigravity (Gemini 4 Hydrogen (Medium)) reviewed the parent home and child detail screens (attendance, grades, behavior, check-in/out tabs), the plain-Dart record rules (record scoping, attendance rate, subject trends, gate sessions, "needs attention"), the parent link and clock providers, the shared cards and states, and the three parent test files, and made changes | Rewrote the child lookup to use a parent-to-children link map instead of `students.take(2)` and added a locked screen for a child the parent does not own; moved the derived rules out of `build()` into `domain/` and the providers; injected the clock through `nowProvider`; added loading, error, and empty states to every tab; moved the files into `lib/features/parent/**` and `test/features/parent/**` with `package:parentlink/...` imports | I reviewed the drafted code and made the fixes listed above. `flutter test test/features/parent` passed (29 tests) on `main` at commit `3c9be5c` using Flutter 3.47.7. |


## Which tasks did we do without an assistant first?

None — all Milestone 1 code and tests were drafted with AI assistance and reviewed/verified before submission.

## Problems found in AI output

- Replaced deprecated dropdown `value` parameters with `initialValue`.
- Moved sample students from a global list in `in_memory_school_repository.dart` into `InMemoryStudentRepository` and `studentsProvider`.
- Unnested the `"Import CSV text"` card from inside `"Add a user"` in `ManageUsersScreen`.
- Updated `teacher_screens_test.dart` to wait for the floating `SnackBar` before tapping `"Save report"` a second time.
- Added an `if (!mounted) return;` check after `await showDatePicker` in `PostAnnouncementScreen`.
- Messaging review fixes: replaced `senderId != contact.id` with `senderId == currentUserId`, scoped seeded threads per auth user ID, aligned `Conversation`/`ChatMessage` with `PROPOSAL.md` (`parentId`, `teacherId`, `studentId`, `receiverId`, `content`, `isRead`, `createdAt`), and fixed the relative `user.dart` import in `contact_avatar.dart`.
- Parent screens: the drafted code picked the first two students from `studentsProvider` when a parent had no link, so a parent could see another family's child. It now uses the parent-to-children link map and shows a locked screen for an unlinked id.
- Parent screens: the drafted code computed attendance rate, subject trends and "needs attention" inside `build()`. Moved them to `lib/features/parent/domain/child_records.dart`, `lib/features/parent/domain/child_overview.dart` and the providers, so they can be unit tested.
- Parent screens: the drafted code called `DateTime.now()` inside the widgets. Added `nowProvider` for the clock so tests can set the time.

## Individual declaration

Each member completes one row. List the files you can explain, including the ones an assistant helped with.

| Name | I wrote or reviewed and can explain these files | I entered no passwords, keys or personal data into an AI tool (yes / no) | Signature |
|---|---|---|---|
| Tamirat Petros | `lib/features/school_data/**`, `lib/features/students/**`, `lib/features/teacher/**`, `lib/features/users/**`, `lib/core/widgets/parent_link_widgets.dart` | yes | Tamirat Petros |
| Yeamlak Fiseha | `lib/main.dart`, `lib/app.dart`, `lib/core/router/**`, `lib/core/theme/**`, `lib/features/auth/**`, `lib/features/students/**`, and the initial `lib/features/school_data/**` implementation | yes | Yeamlak Fiseha |
| Surafel Kassa | `lib/features/messaging/**`, `lib/core/router/routes.dart`, `lib/core/router/app_router.dart`, `test/messaging_test.dart` | yes | Surafel Kassa |
| Wakgari Eshetu | `lib/features/parent/domain/**`, `lib/features/parent/presentation/**`, `test/features/parent/**` | yes | Wakgari Eshetu |

Date: 21 December 2026

## Milestone 2 — AI usage and declarations

The group reported the following uses. Tool names were not provided for the
explanation and review sessions. Levels follow the Milestone 1 usage categories.

| Member | PRs | Reported AI use | Level |
|---|---|---|---|
| Yeamlak Fiseha | #16, #21 | Used AI for explanations of the task and approach in #16. In #21, AI reviewed the code and Yeamlak made adjustments based on the feedback. | 1 for #16, 2 for #21 |
| Wakgari Eshetu | #19 | Asked AI to explain parts of the task that were unclear. | 1 |
| Surafel Kassa | #20 | Asked AI to explain parts of the task that were unclear. | 1 |
| Tamirat Petros | #17, #18, #22 | Used AI for explanations in #17 and #18. In #22, AI reviewed work and Tamirat made adjustments based on the feedback. | 1 for explanations, 2 for review |

The earlier disclosure also records generated drafts in the work below.
These uses remain part of the disclosure alongside the reported explanations
and reviews.

| Tool | Scope | Level | Changes and verification |
|---|---|---|---|
| Codex (GPT-6) | QA tests and documentation in PRs #17–#18 | 2 | Reviewed the QA tests and setup/coverage documentation, identified issues and suggested improvements, including removing the duplicate Firebase adapter. Provided recommendations for Flutter analysis, testing, and PR description updates. |
| Codex (GPT-6) | `backend/**`, REST verifier, accessibility tests and milestone documentation | 2 | Reviewed the backend implementation, REST verifier, accessibility tests and milestone documentation. Identified issues and suggested corrections, including improvements to the small-screen label. Provided recommendations for backend, Dart and Flutter verification on the local integration branch. |

The team previously recorded a preference for levels 0–2. The work above
includes generated drafts and is disclosed as level 3. Each member should
confirm their own usage and verification, record whether they shared sensitive
information with an AI tool, and sign and date their declaration before
submission. The names and date below were supplied for the group.

### Individual confirmation

Each member should review the entries above and complete their own row.

| Member | PRs I can explain | I entered no passwords or personal data into AI tools (yes/no) | Signature and date |
|---|---|---|---|
| Yeamlak Fiseha | #16| Yes | Yeamlak Fiseha, 12/22/2026 |
| Wakgari Eshetu | #19  | Yes | Wakgari Eshetu, 12/22/2026 |
| Surafel Kassa | #20 | Yes | Surafel Kassa, 12/22/2026 |
| Tamirat Petros | #17, #18 | Yes | Tamirat Petros, 12/22/2026 |

## Milestone 3 — final work declarations

These entries document the AI use reported for the final testing, release, and
documentation work. Each member must review their own entry and add or confirm
their signature and date before submission.

| Member | PRs / work | Actual AI use | What the member personally changed or verified | Signature and date |
|---|---|---|---|---|
| Tamirat Petros | PRs #25 and #30; testing, CI, backend evidence, `docs/PR5_TEST_REPORT.md`, `MILESTONE.md`, and `.github/workflows/ci.yml` | In the first PR, used AI to understand the task and explain what was expected. In the second PR, used AI to review the work and suggest improvements or edits to the files. | Personally reviewed the suggested changes, updated the testing and CI evidence, and verified the reported analysis, Flutter test, backend test, and coverage results. | Tamirat to confirm: __________ |
| Surafel Kassa | PRs #20 and #27; messaging and QR camera work, plus `USER_TEST.md` | Used AI to explain parts of the task that were unclear, as recorded in the earlier declaration. | Personally implemented and verified the messaging/QR work and supplied the real-user QR check-in test report and retest result. | Surafel to confirm: __________ |
| Yeamlak Fiseha | PRs #24 and #31; final release, Firebase setup, documentation, and integration | Completed the first PR independently while using AI to explain the task. For the second edit, used AI to review the work and made edits based on that review. | Personally reviewed the suggestions, made the final release and Firebase/documentation changes, and verified the local configuration and available CI evidence. | Yeamlak to confirm: __________ |

All three members confirm that they did not enter passwords, private keys, or
other sensitive personal data into an AI tool: **each member must confirm this
for themselves before submission**.
