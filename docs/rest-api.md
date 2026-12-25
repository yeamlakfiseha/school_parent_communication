# ParentLink REST API

The repository includes a small Express service for school data. It stores the
latest payload in `server/data/school-data.json`, so a POST survives a server
restart without requiring a database.

## Start the service

```bash
cd server
npm install
npm start
```

The service listens on `http://127.0.0.1:3000` by default. Set `PORT` to use a
different port:

```bash
PORT=3001 npm start
```

For the Android emulator, the host machine is available at
`http://10.0.2.2:3000`.

## Endpoints

- `GET /health` returns `{ "status": "ok" }`.
- `GET /api/school-data` returns the six school-data collections.
- `POST /api/school-data` validates the collection shape, atomically replaces
  the JSON-backed data, and returns the saved payload.

The accepted collections are `attendance`, `grades`, `behaviorReports`,
`checkInOut`, `announcements`, and `schedule`. Missing collections are stored
as empty arrays. The service is intentionally local and has no authentication;
put it behind an authenticated gateway before production use.
