# Privacy notice

ParentLink is a course project. The default Flutter build uses in-memory demo
repositories and does not transmit data. The optional REST service stores
school data in its configured local database or JSON-backed development store.

Do not use real children’s names, contact details, health information, grades,
or other personal data in this repository or in demonstrations. A production
deployment must add authentication, authorization, encryption, a documented
retention period, and ways to delete or correct personal data.

## AI term summary

The AI term summary is off by default. The parent must turn it on before use.
When it is on, the app sends only these anonymous school records to our server:

- the term name
- attendance counts (present, late, absent)
- subject names and scores
- behavior note text and severity

The app does not send the child’s name, student ID, parent details, or login
token. The server sends the same anonymous records to the AI provider (Gemini)
to write the summary. The AI provider key stays on the server and is never in
the app.

The app shows a disclosure before the request. The parent sees the draft
summary and must confirm it before the app saves or acts on it. The parent can
discard the draft or use a local template instead. Consent and confirmed
summaries stay in memory for the current app session only.

Do not send real student records to a live AI provider in this course project.
For production, review the AI provider’s data terms and add retention and
deletion rules for any stored summaries.

## Camera and QR scanning

The Android manifest declares `android.permission.CAMERA` (with
`android.hardware.camera` marked `required="false"`). Camera access is used
only on the Teacher Check-In/Out screen to scan student ID QR codes (such as
`s-101` or `parentlink:student:s-101`) for recording arrival and departure.

- Permission is requested only when the user chooses to enable camera
  scanning, via `PermissionHandlerCameraService`.
- If permission is denied, permanently denied, restricted, or unavailable on the
  device, the screen keeps working using the manual student selector fallback.
- Camera frames are processed locally on-device by `mobile_scanner` solely to
  decode the QR payload; the app does not capture, store, or upload photos or
  video.
