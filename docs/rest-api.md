# REST API integration

The Flutter client reads and writes `/api/school-data`. GET returns six lists
named `attendance`, `grades`, `behaviorReports`, `checkInOut`,
`announcements` and `schedule`. POST sends a complete snapshot and replaces
the local demo database transactionally. Invalid snapshots return HTTP 400.
The server also provides GET `/health` and POST `/api/term-summary`.

## AI term summary

`POST /api/term-summary` accepts only anonymous term records: `term`,
`attendance` counts, `grades` (subject and score) and `behavior` descriptions
with severity. A body with a name, student ID or any extra field returns
HTTP 400. The server adds the AI provider key from `GEMINI_API_KEY` (never
sent to the app) and returns `{"summary": "..."}`. Error codes are 422
`refused`, 502 `invalid`, 504 `slow` and 503 `unavailable`. See
[AI_FEATURE.md](../AI_FEATURE.md) for the full contract and examples.

## Local backend

From the repository root, run `cd backend`, `npm ci`, then `npm start`.
Node.js 24 or newer is required. See [backend setup](../backend/README.md) for
the SQLite path and environment variables. The server defaults to
`http://127.0.0.1:3000` and uses synthetic records. It has no authentication
and must remain local. No hosted backend URL has been supplied.

## Flutter

For an Android emulator run

```sh
flutter run --dart-define=USE_REST_API=true --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

Use `http://127.0.0.1:3000` for a desktop app on the same machine.
Firebase takes precedence when configured. Android may restrict local HTTP
connections. Stop the server and use Retry to check failure handling, then
restart it and retry.

## Verification

```sh
dart run tool/verify_backend.dart http://127.0.0.1:3000
dart run tool/verify_backend.dart http://127.0.0.1:3000 --verify-write
dart run tool/verify_local_backend.dart
```

The write check is restricted to loopback and posts the retrieved snapshot
back to the server. Run it only against the isolated demo database with no
concurrent writers. The captured [live output](verification/rest-live.txt)
used an in-memory database at port 31847. The
[captured response](../backend/examples/school-data.response.json) came from
a running local server.

The isolated server restart and retry check is recorded in
[rest-retry.txt](verification/rest-retry.txt).
