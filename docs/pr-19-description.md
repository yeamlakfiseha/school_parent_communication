# PR #19 — Load school records from the Express REST API

Branch: `wakgari_eshetu` → `main`
Owner: Wakgari Eshetu

## What this PR does

The parent and teacher screens can now read school records from the Express
backend instead of the in-memory demo data.

- Adds one shared REST client (`HttpApiClient`) on `dart:io`. No new package.
- Adds `SchoolRemoteDataSource` for the endpoint and the parsing.
- Adds `SchoolRepositoryImpl` for the shared `SchoolRepository` contract.
- Adds `SchoolDataResponse`, which accepts `camelCase` and `snake_case` keys
  and a `data` wrapper, and turns a bad record into a clean error.
- Wires the client in Riverpod and picks REST or in-memory data in one place.
- Keeps the existing retry UI: `schoolDataUnavailable` shows the message and a
  **Retry** button.

## Endpoint

```
GET /api/school-data
Accept: application/json
```

One answer with six lists: `attendance`, `grades`, `behaviorReports`,
`checkInOut`, `announcements`, `schedule`. The full shape and the write route
are in [docs/rest-api.md](rest-api.md).

## Review fixes in this update

| Review item | Fix |
|---|---|
| Shared repository contract | `save()` is now in `SchoolRepository`, and both the REST and the in-memory class implement it. #16 does not need to change the interface. |
| Verify the backend endpoint | `tool/verify_backend.dart` checks a real server with the app's own client and parser. Result for the Express backend: **not run**, because the backend code is not in this repository. The backend owner must run it. The same check passes against the local server in `tool/fake_school_server.dart`. |
| Show a working REST integration | `test/features/school_data/rest_live_integration_test.dart` starts a real HTTP server and runs with `--dart-define=USE_REST_API=true`. One test pumps `ParentHomeScreen` and finds the announcement the server sent. |
| Coordinate the provider | `schoolDataSourceProvider` and `schoolRepositoryProvider` are the only place that chooses a source. `main.dart` does not choose. A new source adds one enum value and one case. The rules for #16 and #20 are in [docs/rest-api.md](rest-api.md). |
| Authentication | The client sends `Authorization: Bearer <token>` from `apiAuthTokenProvider`, or nothing when no token exists. 401 and 403 become `ApiFailureKind.unauthorized`. The backend owner must confirm whether the route needs a token. |
| Explain the PR | This file, plus the endpoint, the rules and the verification results in [docs/rest-api.md](rest-api.md). |

## Results

```
flutter test test/core/network test/features/school_data
  All tests passed (37)

flutter test test/features/school_data/rest_live_integration_test.dart \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=http://127.0.0.1:3999
  All tests passed (4), including the parent home screen with data from the server

dart run tool/verify_backend.dart http://127.0.0.1:3999
  PASS: attendance 2, grades 2, behaviorReports 1, checkInOut 1,
        announcements 1, schedule 1
```

## To run it

```bash
# demo without the backend
dart run tool/fake_school_server.dart

flutter run \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=http://10.0.2.2:3999
```

## Not done

- The real Express route is not confirmed. The backend owner must run
  `dart run tool/verify_backend.dart <backend URL>` and add the output.
- The write route (`POST /api/school-data`) has no backend owner confirmation.
- The app was not started on a phone or emulator. The screens were checked in
  widget tests only.
