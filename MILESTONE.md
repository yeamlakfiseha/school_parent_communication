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
| Tests present; analyzer and tests clean (1) | 0/1 | Tests could not start because the sandbox denied local test-server sockets; `flutter analyze --fatal-infos` reports 29 info-level deprecation issues. See output below. |
| Repository hygiene (1) | Pending group confirmation | PRs #1–#9 are merged with merge commits in local history; peer-review records could not be confirmed here. |
| Individual oral check (3) | 0/3 pending | Instructor results are not available. |
| **Total (10)** | **4.5/10 draft; confirm as a group** | **Review records, repository-hygiene score and oral checks remain to be confirmed.** |

## Before Milestone 2

Integrate Wakgari's parent screens into `lib/features/parent/`, remove the parent-only entrypoint, move the tests under `test/`, and make `SchoolRepository` asynchronous before building REST support on these screens. Those follow-up edits exist locally but are excluded from the `m1` tag.

## Verification output

The tagged source is based on `88afc20` (`Merge pull request #9 ...`). Checks were run in a detached worktree at that revision on 19 December 2026 using Flutter 3.50.3 / Dart 3.14.3. Package resolution was unavailable without network access, so the cached package configuration was used with `--no-pub`.

### `flutter analyze --no-pub --fatal-infos`

```text
Analyzing parentlink-m1-verify...

info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/app.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/core/router/app_router.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/core/theme/app_theme.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/core/widgets/parent_link_widgets.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/admin/presentation/admin_screens.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/auth/presentation/login_screen.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/community/presentation/community_screens.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/leadership/presentation/leadership_screens.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/messaging/presentation/chat_screen.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/messaging/presentation/messages_screen.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/messaging/presentation/widgets/contact_avatar.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/parent/presentation/parent_screens.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/students/presentation/students_screen.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • lib/features/teacher/presentation/teacher_screens.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/app_navigation_test.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/features/teacher/teacher_screens_test.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • test/messaging_test.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/child_detail_screen.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/formatting.dart:3:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/parent_home_screen.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/attendance_summary_card.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/behavior_note_card.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/check_in_session_tile.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/child_status_card.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/parent_states.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/presence_chip.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/features/parent/presentation/widgets/subject_progress_tile.dart:1:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/main.dart:8:1 • deprecated_member_use
info • 'package:flutter/material.dart' is deprecated and shouldn't be used. Use package:material_ui/material_ui.dart instead. This feature was deprecated after v3.47.0-0.0.pre. Try replacing the use of the deprecated member with the replacement • wakgari/test/parent_screens_test.dart:1:1 • deprecated_member_use

29 issues found. (ran in 6.2s)
```

Exit code: 1 (`--fatal-infos`). The ordinary `flutter analyze --fatal-infos` attempt stopped during package resolution because it could not reach pub.dev: `Got socket error trying to find package freezed_annotation at https://pub.dev. Failed to update packages.`

### `flutter test --no-pub`

```text
00:00 +0: loading /tmp/parentlink-m1-verify/test/messaging_test.dart
00:00 +0 -1: loading /tmp/parentlink-m1-verify/test/messaging_test.dart [E]
Failed to load "/tmp/parentlink-m1-verify/test/messaging_test.dart": Failed to create server socket (OS Error: Operation not permitted, errno = 1), address = 127.0.0.1, port = 0
00:00 +0 -2: loading /tmp/parentlink-m1-verify/test/features/teacher/teacher_screens_test.dart [E]
Failed to load "/tmp/parentlink-m1-verify/test/features/teacher/teacher_screens_test.dart": Failed to create server socket (OS Error: Operation not permitted, errno = 1), address = 127.0.0.1, port = 0
00:00 +0 -3: loading /tmp/parentlink-m1-verify/test/features/students/students_provider_test.dart [E]
Failed to load "/tmp/parentlink-m1-verify/test/features/students/students_provider_test.dart": Failed to create server socket (OS Error: Operation not permitted, errno = 1), address = 127.0.0.1, port = 0
00:00 +0 -4: loading /tmp/parentlink-m1-verify/test/features/school_data/school_data_provider_test.dart [E]
Failed to load "/tmp/parentlink-m1-verify/test/features/school_data/school_data_provider_test.dart": Failed to create server socket (OS Error: Operation not permitted, errno = 1), address = 127.0.0.1, port = 0
00:00 +0 -5: loading /tmp/parentlink-m1-verify/test/app_navigation_test.dart [E]
Failed to load "/tmp/parentlink-m1-verify/test/app_navigation_test.dart": Failed to create server socket (OS Error: Operation not permitted, errno = 1), address = 127.0.0.1, port = 0
Some tests failed.

Failing tests:
  /tmp/parentlink-m1-verify/test/app_navigation_test.dart: loading /tmp/parentlink-m1-verify/test/app_navigation_test.dart
  /tmp/parentlink-m1-verify/test/features/school_data/school_data_provider_test.dart: loading /tmp/parentlink-m1-verify/test/features/school_data/school_data_provider_test.dart
  /tmp/parentlink-m1-verify/test/features/students/students_provider_test.dart: loading /tmp/parentlink-m1-verify/test/features/students/students_provider_test.dart
  /tmp/parentlink-m1-verify/test/features/teacher/teacher_screens_test.dart: loading /tmp/parentlink-m1-verify/test/features/teacher/teacher_screens_test.dart
  /tmp/parentlink-m1-verify/test/messaging_test.dart: loading /tmp/parentlink-m1-verify/test/messaging_test.dart
```

Exit code: 1. The test runner could not bind its local Dart test-server sockets in this environment, so no test assertions ran.
