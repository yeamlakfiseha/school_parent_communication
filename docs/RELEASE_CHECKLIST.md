# Release checklist

- [x] Flutter project metadata and dependency manifest are present.
- [x] Android runner is included under `android/`.
- [x] Offline in-memory demo is available.
- [x] Express REST service and startup steps are documented.
- [x] `PRIVACY.md` and `ACCESSIBILITY.md` are present.
- [ ] Run the final `flutter analyze` on the release commit.
- [ ] Run `flutter test --coverage` on the release commit.
- [ ] Install and smoke-test the release APK on a physical Android device.
- [ ] Configure production signing before distribution.
- [ ] Verify the REST service with an authenticated production deployment.
