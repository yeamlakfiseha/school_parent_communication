#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
config_file="${FIREBASE_ANDROID_CONFIG:-$repo_root/firebase-android-config.txt}"

command -v jq >/dev/null || { echo "jq is required." >&2; exit 1; }
command -v flutter >/dev/null || { echo "flutter is required." >&2; exit 1; }

if [[ ! -f "$config_file" ]]; then
  echo "Firebase Android config not found: $config_file" >&2
  echo "Download it with firebase apps:sdkconfig ANDROID --project parenlink-production." >&2
  exit 1
fi

read_config() {
  local value
  value="$(jq -r "$1 // empty" "$config_file")"
  if [[ -z "$value" ]]; then
    echo "Missing Firebase value: $1" >&2
    exit 1
  fi
  printf '%s' "$value"
}

api_key="$(read_config '.client[0].api_key[0].current_key')"
app_id="$(read_config '.client[0].client_info.mobilesdk_app_id')"
messaging_sender_id="$(read_config '.project_info.project_number')"
project_id="$(read_config '.project_info.project_id')"
storage_bucket="$(read_config '.project_info.storage_bucket')"

cd "$repo_root"
exec flutter run --flavor production \
  --dart-define=USE_REST_API=false \
  --dart-define=FIREBASE_API_KEY="$api_key" \
  --dart-define=FIREBASE_APP_ID="$app_id" \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID="$messaging_sender_id" \
  --dart-define=FIREBASE_PROJECT_ID="$project_id" \
  --dart-define=FIREBASE_STORAGE_BUCKET="$storage_bucket"
