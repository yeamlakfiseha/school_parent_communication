# Firebase Setup & Firestore Schema

ParentLink supports Firebase Authentication and Cloud Firestore without committing API keys or platform service files to Git.

## 1. Environment-based configuration

`lib/core/firebase/firebase_config.dart` reads `FirebaseOptions` from `--dart-define` flags at build/run time:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

When these variables are omitted, `initializeFirebaseIfConfigured()` returns `false` and the app falls back to the in-memory repositories for local demo and widget tests.

The production Firebase project is `parenlink-production`, with Android package
`com.parentlink.app`. The downloaded Android configuration is kept locally in
`firebase-android-config.txt`, which is ignored by Git. Use the helper scripts
to pass its values to Flutter without printing the API key:

```sh
tool/run_production_firebase.sh
tool/build_production_firebase.sh
```

The production build uses Firebase instead of the synthetic REST backend. Do
not commit `firebase-android-config.txt`, API credentials, or passwords.

Sensitive files (`google-services.json`, `GoogleServiceInfo.plist`, `.env*`, `lib/firebase_options.dart`) are excluded in `.gitignore`.

## 2. Firestore collections

- `users/{uid}`: `{ id, name, email, phone?, role }` (`parent`, `teacher`, `schoolLeader`, `appAdmin`)
- `students/{studentId}`: `{ id, name, grade, section, parentIds: string[] }`
- `attendance/{recordId}`: `{ id, studentId, date, status, recordedBy }`
- `grades/{recordId}`: `{ id, studentId, subject, score, term, date, recordedBy }`
- `behavior_reports/{recordId}`: `{ id, studentId, description, severity, status, date, reportedBy }`
- `check_in_out/{recordId}`: `{ id, studentId, type, date, recordedBy }`
- `announcements/{announcementId}`: `{ id, title, message, kind, date, createdBy }`
- `schedule/{itemId}`: `{ id, title, day, timeRange, room }`
- `conversations/{conversationId}`: `{ parentId, teacherId, studentId, studentName?, lastMessageAt?, lastMessagePreview? }`
  - `messages/{messageId}`: `{ id, conversationId, senderId, receiverId, content, isRead, createdAt }`

## 3. Security rules & testing

`firestore.rules` enforces authentication and role-based access:
- Unauthenticated requests are denied.
- Parents can only read their own `users/{uid}` document, linked `students`, records for linked students, and their own `conversations`.
- Teachers, school leaders, and app admins have appropriate staff/admin permissions.

Unit tests in `test/features/firebase/` validate auth error mapping, Firestore data sources/repositories, and security-rule behavior using `fake_cloud_firestore`, `firebase_auth_mocks`, and `fake_firebase_security_rules`.

The deployed rules can be updated with:

```sh
firebase deploy --only firestore:rules --project parenlink-production
```
