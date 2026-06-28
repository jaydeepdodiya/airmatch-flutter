#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

flutter run \
  --dart-define=APP_ENV=development \
  --dart-define=USE_AUTH_EMULATOR=true \
  --dart-define=API_BASE_URL="${API_BASE_URL:-http://localhost:3000}" \
  "$@"
