# Accessibility statement and first pass

ParentLink aims to provide usable role-based school communication flows for
parents, teachers, school leaders, and administrators. The current Flutter UI
uses Material controls, visible labels, loading states, error text, and retry
actions in the asynchronous data flows.

This is a first pass, not a claim of full WCAG or platform conformance. Before
release, test every role on Android and web with a screen reader, large text,
keyboard navigation, focus restoration, and a contrast checker. Record the
device, operating-system version, screen, and result for each issue, then fix
blocking issues before distribution.

Known follow-up checks are tracked in [`docs/ACCESSIBILITY_CHECKLIST.md`](docs/ACCESSIBILITY_CHECKLIST.md).
