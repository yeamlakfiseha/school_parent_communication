# User test: running ParentLink on a phone

## Finding

Yes. This is a Flutter app with an Android runner and two Android product
flavours, so it can be run on a physical Android phone with USB debugging
enabled. The repository does not contain an iOS runner, and iOS builds require
macOS/Xcode, so iPhone testing is not available from this Linux workspace.

## What I confirmed in the local folder

- Flutter version required: `3.47.7` (`flutter-version.txt`).
- Android support is present under `android/`.
- The development application ID is `com.parentlink.app.development`.
- The app includes camera permission and QR-scanner code, so Android permission
  testing is supported.
- The development app uses the local REST backend by default.
- The default development backend URL is `http://10.0.2.2:3000`. That address
  is for an Android emulator only; a physical phone cannot use it.
- The local backend currently binds to `127.0.0.1` by default. A physical phone
  cannot reach that loopback address either.
- The app has local-storage fallback when REST is disabled, so a basic offline
  UI walkthrough can run without the backend.

## Recommended physical Android phone setup

The project now includes `tool/run_phone.sh`, which is the recommended USB
workflow. It keeps the backend on loopback and uses `adb reverse` to make the
phone's `127.0.0.1:3000` reach the computer's backend.

```sh
cd backend
npm ci
cd ..
tool/run_phone.sh
```

The script requires an authorized Android phone with USB debugging enabled.
It starts the backend, launches Flutter, and cleans up the forwarding when the
run ends.

### Manual wireless setup

1. On the phone, enable Developer options and USB debugging, connect it by USB,
   approve the computer authorization prompt, and check it with:

   ```sh
   adb devices
   ```

2. For a full development run, put the phone and computer on the same Wi-Fi
   network. Find the computer's LAN IP address, for example `192.168.1.25`.

3. Start the synthetic local backend so it listens on the LAN interface:

   ```sh
   cd backend
   HOST=0.0.0.0 npm start
   ```

   Only use this with the synthetic demo data. The backend has no
   authentication and must not be exposed to the public internet.

4. From another terminal at the repository root, run the development flavour
   with the computer's LAN IP:

   ```sh
   flutter run --flavor development \
     --dart-define=USE_REST_API=true \
     --dart-define=API_BASE_URL=http://192.168.1.25:3000
   ```

   Replace `192.168.1.25` with the computer's actual LAN IP. Allow port 3000
   through the computer firewall only on the trusted private network if the
   phone cannot connect.

5. In the app, test login, parent/teacher screens, messaging, attendance and
   QR camera permission. The demo accounts are documented in `README.md`; a
   demo password is any non-empty password.

## Offline UI-only option

If the backend is not needed, run with REST disabled:

```sh
flutter run --flavor development --dart-define=USE_REST_API=false
```

This uses the app's local data source and is useful for checking navigation,
layout, permissions and local persistence. It does not test live REST or
Firebase behavior.

## Emulator option

An Android emulator can use the repository's default backend address:

```sh
cd backend
npm start

# In another terminal, from the repository root:
flutter run --flavor development
```

For an emulator, `10.0.2.2` maps to the computer running the backend.

## Verification limits in this workspace

- Flutter and the Android SDK are installed and the Android toolchain is
  available.
- No Android phone or emulator was connected during this check.
- `flutter build apk --debug --flavor development` could not finish because
  the environment could not reach `pub.dev` to refresh package metadata.
- The backend test command also failed in this environment before reporting
  individual assertions. This does not change the phone-run configuration
  above; rerun `npm test` after dependencies and the normal Node environment
  are available.

## Conclusion

The practical route is a physical Android phone over USB, with the backend
bound to `0.0.0.0` and `API_BASE_URL` set to the computer's LAN IP. For a
quick UI-only test, disable REST and run the development flavour locally.

## Comparison with the course repository

I compared this project with the course repository's project and networking
guidance:

- The course project requires an app that runs on Android and includes a real
  device feature. Testing camera permission and QR scanning on a physical phone
  is therefore appropriate for the assignment.
- The course's Week 9 networking notes explicitly say that `10.0.2.2` works
  only in the Android emulator. A physical phone must use the computer's LAN IP
  through a `--dart-define` URL.
- The course's Week 10 Firebase notes use the same pattern for emulators and
  say that physical phones need the computer's IP address; the emulator host
  must be configured to listen on a reachable interface.
- Therefore, the fact that the default URL cannot work on a physical phone is
  not an issue with Flutter or with the course requirements.
- There is a project-level setup gap: this repository defaults the backend to
  `127.0.0.1` and documents `10.0.2.2`, but does not document the physical-phone
  combination of `HOST=0.0.0.0` plus the computer's LAN IP. That gap is fixed for
  testing by the commands above; it would be worth adding to the main README
  if physical-device testing is expected from other group members.

Reference: [course project](https://github.com/betsegawlemma/mobile-application-development-course/tree/main/project)
and [course networking guidance](https://github.com/betsegawlemma/mobile-application-development-course/blob/main/weeks/week09-networking/README.md).
