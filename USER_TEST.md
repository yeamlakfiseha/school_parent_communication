# User Test — QR Check-In Camera Feature

## Participant

- **Who:** Petros Abebe, dormmate
- **Date:** 2026-12-30
- **Device & OS:** Samsung Galaxy A14, Android 14, development flavour

## Three things they did

1. Signed in as a teacher (`teacher@parentlink.test` / `demo`) and navigated to
   Student check-in from the teacher home screen.
2. Tapped **Enable camera**, granted camera permission, and scanned a QR code
   containing `parentlink:student:s-101` to record check-in, then switched to
   **Check out** and scanned the same code again.
3. Tested denying camera permission (tapped **Try again**), permanently
   denying it (opened **Open settings**, enabled permission, and tapped
   **Check again**), and tested the manual student dropdown fallback.

## Two problems found

1. **Rescanning the same student QR code when switching Check in → Check out
   was ignored:** After scanning `parentlink:student:s-101` for check-in,
   toggling the segmented button to Check out and pointing at the same QR code
   did not trigger a new scan because `_lastScannedRaw` had not been cleared.
2. **Stuck on “Open settings” after enabling permission in Android Settings:**
   When the participant denied permission twice (`permanentlyDenied`), went to
   Android Settings to allow the camera, and pressed Back, the screen still
   showed only **Open settings** with no way to re-check permission.

## What we changed

1. Cleared `_lastScannedRaw` on mode change and save failure: Updated
   `_QrScannerScreenState` in
   `lib/features/teacher/presentation/teacher_screens.dart` so toggling
   **Check in / Check out** or catching a save error resets
   `_lastScannedRaw = null`, allowing the same QR code to be scanned
   immediately.
2. Added a **Check again** button for `permanentlyDenied`: Added **Check
   again** below **Open settings** in `_buildScannerArea`, so returning from
   Android Settings lets the user re-check permission and start the camera
   preview immediately.

## Retest result

Retested on the updated build: both check-in and check-out scans on
`parentlink:student:s-101` succeeded, and returning from Settings after
allowing camera permission and tapping **Check again** opened the live scanner
preview.
