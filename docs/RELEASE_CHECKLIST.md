# Initial release and accessibility checklist

## Release

- [ ] Confirm the release commit and Flutter version.
- [ ] Run `flutter pub get` and review dependency changes.
- [ ] Run `flutter analyze --fatal-infos` and `flutter test --coverage`.
- [ ] Review the coverage report and investigate failures or regressions.
- [ ] Smoke-test sign-in, role navigation, attendance, reports and messaging
  on each supported platform.
- [ ] Verify backend configuration, authentication and access rules in a
  separate integration environment before enabling remote data.
- [ ] Confirm no credentials or personal student data are included.
- [ ] Obtain peer review and record the release tag and known limitations.

## Accessibility

- [ ] Navigate sign-in and key flows using only a keyboard.
- [ ] Check screen-reader labels, focus order and announcements for errors.
- [ ] Check text scaling and small-screen layouts for clipping.
- [ ] Check contrast in supported themes and avoid color-only status cues.
- [ ] Verify touch target sizes and retry actions on a real device.
- [ ] Record the platform, assistive technology and any issues found.

## QA pass

On Windows, Flutter 3.47.9, the automated sign-in widget check passed with
1.8× text scaling. It checks the email and password labels and the sign-in
button height. This covers one screen only.

The analyzer and 50 tests passed on the QA branch. The release commit,
course Flutter version, live backend, keyboard navigation, screen readers,
contrast and device checks remain pending. Record results here after testing.
