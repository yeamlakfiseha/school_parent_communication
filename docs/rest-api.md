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

Rules the app follows:

- `snake_case` keys (`student_id`, `behavior_reports`) are also accepted.
- A `data` object around the six lists is also accepted.
- A list the server leaves out becomes an empty list.
- Dates are ISO-8601 strings.
- `status` is `present`, `absent` or `late`. `severity` is `low`, `medium` or
  `high`.

If the backend returns one record per student instead, the path and the shape
change in `SchoolRemoteDataSource` and `SchoolDataResponse` only.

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

## Files

| File | Purpose |
|---|---|
| `lib/core/network/api_client.dart` | Shared `dart:io` REST client with one timeout |
| `lib/core/network/api_exception.dart` | One failure type for the whole app |
| `lib/core/network/network_providers.dart` | Base URL, REST switch, client provider |
| `lib/features/school_data/data/datasources/school_remote_datasource.dart` | Endpoint and response parsing |
| `lib/features/school_data/data/models/school_data_response.dart` | JSON to `SchoolData` |
| `lib/features/school_data/data/repositories/school_repository_impl.dart` | `SchoolRepository` over REST |
| `lib/features/school_data/presentation/school_data_provider.dart` | Chooses REST or in-memory |

## Tests

```bash
flutter test test/core/network test/features/school_data
```

Covered: a 200 answer, URL joining, 401, 404, 500, a body that is not JSON, an
empty answer, a timeout, a dropped connection, `snake_case` keys, a `data`
wrapper, a missing list, a wrong list type, an incomplete record, a network
failure passed to the caller, and REST data reaching `schoolDataProvider`.
