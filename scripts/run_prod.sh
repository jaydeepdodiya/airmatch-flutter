#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${API_BASE_URL:?Set API_BASE_URL to your production API, e.g. https://airmatch-api.onrender.com}"

flutter run \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  "$@"
