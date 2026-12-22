# REST API integration

Owner: Wakgari Eshetu (REST API and remote data).
Backend: Tamirat Petros (Express and MySQL API).

## Turn the REST data on

The in-memory demo data stays the default, so widget tests and the offline
walkthrough do not change. Start the app with these two settings to read from
the school server:

```bash
flutter run \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

`10.0.2.2` is the host machine as seen from the Android emulator. Use the real
host address for a phone or a hosted server. No host or key is stored in the
source.

If the server needs a token for a manual test, add
`--dart-define=API_TOKEN=<token>`. A real sign-in supplies the token through
`apiAuthTokenProvider` instead.

## Endpoint we need

```
GET /api/school-data
Accept: application/json
```

One answer with six lists:

```json
{
  "attendance": [
    {
      "id": "a1",
      "studentId": "s-101",
      "date": "2026-12-20T08:00:00.000",
      "status": "present",
      "recordedBy": "Ms. Selam"
    }
  ],
  "grades": [
    {
      "id": "g1",
      "studentId": "s-101",
      "subject": "Mathematics",
      "score": 88,
      "term": "Term 1",
      "date": "2026-12-18T00:00:00.000",
      "recordedBy": "Ms. Selam"
    }
  ],
  "behaviorReports": [
    {
      "id": "b1",
      "studentId": "s-101",
      "description": "Helped a classmate.",
      "severity": "low",
      "status": "Positive note",
      "date": "2026-12-19T00:00:00.000",
      "reportedBy": "Ms. Selam"
    }
  ],
  "checkInOut": [
    {
      "id": "c1",
      "studentId": "s-101",
      "checkedIn": true,
      "time": "2026-12-20T07:42:00.000",
      "recordedBy": "Gate staff"
    }
  ],
  "announcements": [
    {
      "id": "n1",
      "title": "Science afternoon",
      "message": "Join us in the hall.",
      "kind": "Event",
      "date": "2026-12-22T00:00:00.000",
      "createdBy": "School office"
    }
  ],
  "schedule": [
    {
      "id": "sc1",
      "title": "Term 1 assessments",
      "startDate": "2026-12-26T00:00:00.000",
      "endDate": "2026-12-31T00:00:00.000",
      "description": "Bring the required materials."
    }
  ]
}
```

A write sends the same six lists back:

```
POST /api/school-data
Content-Type: application/json
```

The answer may be `204 No Content`. This route is what #16 needs for its
`save()`. It is not confirmed by the backend owner yet; the app reports a
clean error if the server does not have it.

Rules the app follows:

- `snake_case` keys (`student_id`, `behavior_reports`) are also accepted.
- A `data` object around the six lists is also accepted.
- A list the server leaves out becomes an empty list.
- Dates are ISO-8601 strings.
- `status` is `present`, `absent` or `late`. `severity` is `low`, `medium` or
  `high`.

If the backend returns one record per student instead, the path and the shape
change in `SchoolRemoteDataSource` and `SchoolDataResponse` only.

## Authentication

The client sends `Authorization: Bearer <token>` when a token is available, and
sends no header when it is not.

- `apiAuthTokenProvider` returns the token. It is `null` today, because the
  in-memory sign-in has no server session.
- The sign-in work replaces that provider value. No data source changes.
- `API_TOKEN` from the build settings is used for a manual test only.
- HTTP 401 and 403 become `ApiFailureKind.unauthorized`, and the screen asks
  the parent to sign in again.

The backend owner must confirm whether the route needs a token at all.

## One contract for every source

`SchoolRepository` in `lib/features/school_data/domain/school_repository.dart`
is the shared contract:

```dart
abstract interface class SchoolRepository {
  Future<SchoolData> loadInitialData();
  Future<void> save(SchoolData data);
}
```

REST (`SchoolRepositoryImpl`), in-memory (`InMemorySchoolRepository`), local
storage (#16) and Firebase (#20) all implement it. `save()` is in the contract
now, so #16 does not change the interface or the REST class when it adds writes.

### How the sources coexist

One place chooses the source: `schoolRepositoryProvider` in
`lib/features/school_data/presentation/school_data_provider.dart`. It reads
`schoolDataSourceProvider`, which returns `SchoolDataSourceKind.restApi` when
`USE_REST_API` is true and `SchoolDataSourceKind.local` otherwise. The `local`
value comes from #16 and saves records in local storage.

Rules agreed for #16 and #20:

1. `main.dart` never selects a source and never overrides
   `schoolRepositoryProvider`. It only starts the app. The provider picks the
   source, so REST can run when `USE_REST_API` is true.
2. A new source adds one `SchoolDataSourceKind` value and one `switch` case.
   It does not edit the screens or the provider that loads the data.
3. Tests override `schoolDataSourceProvider` with `inMemory`, because the test
   host has no local storage plugin.
4. Local storage (#16) and Firebase (#20) come after this change and do not
   change the REST files.

## Failures the app handles

| Case | Result |
|---|---|
| No connection or a dropped socket | `ApiFailureKind.network`, message asks the parent to check the internet |
| No answer inside 10 seconds | `ApiFailureKind.timeout` |
| HTTP 401 or 403 | `ApiFailureKind.unauthorized` |
| HTTP 404 | `ApiFailureKind.notFound` |
| Any other error status | `ApiFailureKind.server`, retry allowed |
| Body that is not JSON, is empty, or a record with a missing field | `ApiFailureKind.badResponse` |

`schoolDataUnavailable` shows the message and a **Retry** button. The provider
does not retry on its own, so a down server is not hit in a loop.

## Verify the backend

Two tools are in `tool/`:

```bash
# 1. A local server with the agreed answer, for a demo without the backend.
dart run tool/fake_school_server.dart

# 2. A check of a real server against the contract. PASS means the app can
#    read that server.
dart run tool/verify_backend.dart http://localhost:3000
dart run tool/verify_backend.dart https://host --token "$TOKEN"
```

`verify_backend.dart` uses the same client and parser as the app.

## Verification results

Run on 22 December 2026:

| Check | Command | Result |
|---|---|---|
| Six lists over a socket, real client | `flutter test test/core/network test/features/school_data` | PASS, 37 tests |
| REST switch on, data path and parent home screen | `flutter test test/features/school_data/rest_live_integration_test.dart --dart-define=USE_REST_API=true --dart-define=API_BASE_URL=http://127.0.0.1:3999` | PASS, 4 tests, the parent home shows the announcement the server sent |
| Contract check against a local server | `dart run tool/verify_backend.dart http://127.0.0.1:3999` | PASS, attendance 2, grades 2, behaviorReports 1, checkInOut 1, announcements 1, schedule 1 |
| Real Express backend | `dart run tool/verify_backend.dart <backend URL>` | NOT RUN. The backend code is not in this repository. The backend owner must run it and paste the output here. |

## Files

| File | Purpose |
|---|---|
| `lib/core/network/api_client.dart` | Shared `dart:io` REST client, one timeout, bearer token, GET and POST |
| `lib/core/network/api_exception.dart` | One failure type for the whole app |
| `lib/core/network/network_providers.dart` | Base URL, REST switch, token, client provider |
| `lib/features/school_data/data/datasources/school_remote_datasource.dart` | Endpoint, response parsing, write body |
| `lib/features/school_data/data/models/school_data_response.dart` | JSON to `SchoolData` |
| `lib/features/school_data/data/repositories/school_repository_impl.dart` | `SchoolRepository` over REST |
| `lib/features/school_data/presentation/school_data_provider.dart` | The one place that chooses a source |
| `tool/fake_school_server.dart` | Local server for a demo |
| `tool/verify_backend.dart` | Contract check for a real server |

## Tests

```bash
flutter test test/core/network test/features/school_data
```

Covered: a 200 answer, URL joining, 401, 404, 500, a body that is not JSON, an
empty answer, a timeout, a dropped connection, `snake_case` keys, a `data`
wrapper, a missing list, a wrong list type, an incomplete record, a network
failure passed to the caller, REST data reaching `schoolDataProvider`, the
bearer header, no header without a token, a JSON `POST` with an empty `204`
answer, a `POST` error status, `save()` reaching the server, the source choice,
and a real socket round trip with `USE_REST_API=true`.
