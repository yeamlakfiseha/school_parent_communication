#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
backend_pid=""

cleanup() {
  adb reverse --remove tcp:3000 >/dev/null 2>&1 || true
  if [[ -n "$backend_pid" ]] && kill -0 "$backend_pid" >/dev/null 2>&1; then
    kill "$backend_pid" >/dev/null 2>&1 || true
    wait "$backend_pid" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

command -v adb >/dev/null || { echo "adb is required." >&2; exit 1; }
command -v flutter >/dev/null || { echo "flutter is required." >&2; exit 1; }
command -v npm >/dev/null || { echo "npm is required." >&2; exit 1; }

if ! adb get-state >/dev/null 2>&1; then
  echo "No authorized Android device found. Connect a phone and approve USB debugging." >&2
  adb devices >&2 || true
  exit 1
fi

if [[ ! -d "$repo_root/backend/node_modules" ]]; then
  echo "Backend dependencies are missing. Run 'cd backend && npm ci' first." >&2
  exit 1
fi

echo "Starting the local backend on 127.0.0.1:3000..."
(
  cd "$repo_root/backend"
  HOST=127.0.0.1 npm start
) &
backend_pid=$!

for _ in {1..30}; do
  if curl --silent --fail http://127.0.0.1:3000/health >/dev/null 2>&1; then
    break
  fi
  if ! kill -0 "$backend_pid" >/dev/null 2>&1; then
    echo "The backend stopped before it became ready." >&2
    exit 1
  fi
  sleep 1
done

if ! curl --silent --fail http://127.0.0.1:3000/health >/dev/null 2>&1; then
  echo "The backend did not become ready on port 3000." >&2
  exit 1
fi

adb reverse tcp:3000 tcp:3000
echo "USB port forwarding is active. Starting the development app..."

cd "$repo_root"
exec flutter run --flavor development \
  --dart-define=USE_REST_API=true \
  --dart-define=API_BASE_URL=http://127.0.0.1:3000
