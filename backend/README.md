# ParentLink local REST backend

This is a local demonstration backend using Express and SQLite. It uses
synthetic records and has no authentication. Keep it on loopback and do not
use it for real student information. It does not implement a MySQL deployment.

## Start

Install Node.js 24 or newer. From the repository root run

```sh
cd backend
npm ci
npm start
```

The start command runs `node src/server.js`. The default address is
`http://127.0.0.1:3000`. Stop it with Ctrl+C.

## Endpoints

| Method | Path | Result |
|---|---|---|
| GET | `/health` | Checks the database and returns status, or HTTP 503 |
| GET | `/api/school-data` | Returns the six lists consumed by Flutter, or HTTP 503 |
| POST | `/api/school-data` | Validates and atomically replaces the six lists |
| POST | `/api/term-summary` | Calls the AI provider with anonymous records and returns `{summary}` or an error code |

The Flutter client sends a complete snapshot on save. POST replaces all six
collections, including removing records omitted from the snapshot. Invalid
snapshots return HTTP 400 and leave the database unchanged. This local demo
endpoint has no authentication or concurrency protection.

For a live check in PowerShell

```powershell
Invoke-RestMethod http://127.0.0.1:3000/health
Invoke-RestMethod http://127.0.0.1:3000/api/school-data
```

The captured response from a running local server is in
[`examples/school-data.response.json`](examples/school-data.response.json).
It was captured using the synthetic seed and an in-memory database.

## Database and configuration

The schema, seed and queries live in `src/database.js`. The database is
created on first start, with synthetic demo records. Subsequent starts
preserve the file and do not reseed it.

| Environment variable | Default | Meaning |
|---|---|---|
| `PORT` | `3000` | HTTP port |
| `HOST` | `127.0.0.1` | Bind address |
| `SCHOOL_DB_PATH` | `backend/data/school.sqlite` | SQLite file path, relative to the current directory if supplied, or `:memory:` |
| `SEED_DEMO_DATA` | enabled | Set to `false` to create an empty database on first start |
| `GEMINI_API_KEY` (or `AI_API_KEY`) | empty | Server-only AI provider key. Never put it in the app or repository. Without it `/api/term-summary` returns 503. |
| `AI_MODEL` | `gemini-3.5-flash-lite` | Hosted model used for the term summary |
| `AI_TIMEOUT_MS` | `8000` | Wait before `/api/term-summary` returns 504 `slow` |
| `AI_BASE_URL` | Gemini v1beta URL | Override for a proxy or test server |

Set variables in your shell before starting. No credentials or external
database service are required. Database files and `.env` are ignored by Git.
The server does not automatically load `.env`.

## Container for synthetic demonstrations

From `backend`, build and run the container locally with a persistent volume.

```sh
docker build -t parentlink-demo .
docker run --rm -p 127.0.0.1:3000:3000 -v parentlink-demo-data:/data parentlink-demo
```

Check `http://127.0.0.1:3000/health` and `/api/school-data`. The volume keeps
the SQLite database across container restarts. This container is for synthetic
demonstrations only. The current backend is a local demo and is not ready for
production student data. A production deployment and its URL remain pending.

## Flutter verification

On the branch containing the REST client, start the app with

```sh
flutter run --dart-define=USE_REST_API=true --dart-define=API_BASE_URL=http://10.0.2.2:3000
```

This address is for the Android emulator. For a desktop client on the same
machine use `http://127.0.0.1:3000`. Android may require a local cleartext
network configuration for HTTP. Confirm the client actually selects REST
after integrating the team’s provider changes.

Stop the backend and use Retry in the app to check the network-error state.
Restart the backend and retry again to verify recovery.

## Tests

```sh
npm test
```

The tests exercise the HTTP response, health check, empty data, persistence,
unavailable database, successful writes and rejected invalid writes. The
AI summary tests use an injected fake AI service and fake fetch; they check
success, validation, refused/slow/invalid/unavailable responses and that the
provider key stays on the server. See [AI_FEATURE.md](../AI_FEATURE.md).
