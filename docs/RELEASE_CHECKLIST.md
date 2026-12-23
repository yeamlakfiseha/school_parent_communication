# Milestone 2 release and accessibility checks

| Check | Result |
|---|---|
| Flutter version | 3.47.7, Dart 3.13.5. |
| Dependencies and analysis | Passed on 3.47.7. |
| Coverage | Passed, 117 tests and 83.54% lines, with 3 skipped. |
| Android builds | Debug and x86_64 release APK builds passed with Flutter 3.47.7. The release runner uses debug signing for local verification. |
| REST backend | Local GET, POST, read-back and backend tests passed. |
| REST-enabled widget flow | Four tests passed with a local fixture server. |
| Firebase configuration and rules | Auth and Firestore emulator account, sign-in, role and denial checks passed. |
| Android persistence restart | Passed on Android 26 x86_64 emulator. Saved late attendance, force-stopped, relaunched and confirmed the selected value. [Output](verification/android-persistence.txt). |
| Keyboard navigation | Sign-in Tab focus passed in a 360 × 640 widget test. |
| Screen-reader labels | Sign-in and role navigation semantics passed in widget tests. Android accessibility labels were visible in the emulator UI tree. TalkBack speech was not tested. |
| Text scaling | Sign-in at 1.8× passed in a widget test. |
| Contrast | Sign-in theme surface and primary text pairs passed 4.5:1 checks. |
| Small-screen layout | Sign-in and role navigation at 360 × 640 passed after fixing the presence label. |
| Release tag and peer sign-off | Pending final main verification and peer sign-off. |

Automated checks cover the indicated screens and color pairs. Test full flows,
screen readers and device layouts before release.
