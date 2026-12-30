# Accessibility checklist

- [x] Loading indicators are visible during asynchronous data loads.
- [x] Error states include visible text and retry actions where supported.
- [x] Interactive controls have visible labels, tooltips, or meaningful icons.
- [ ] Test screen-reader traversal and semantic labels on Android and web.
- [ ] Test text scaling and large-font layouts for each role shell.
- [ ] Check color contrast with an accessibility tool.
- [ ] Check keyboard navigation, focus order, and focus restoration.
- [ ] Record the final accessibility pass on the integrated release build.

## Tamirat — functional widget checks

`test/teacher_accessibility_test.dart` covers teacher attendance and report
entry at 360 px and 900 px with 1.0× and 1.8× text. All eight cases passed
after fixing a student dropdown overflow at 360 px with large text. The
dropdown now constrains its selected text to the available width.

The existing login and role-navigation widget tests also passed, including
login keyboard focus, semantic labels and the tested theme contrast pairs.
These checks use Flutter's test environment. TalkBack traversal, physical
device behavior, full keyboard traversal and a complete contrast audit remain
pending for the team.
