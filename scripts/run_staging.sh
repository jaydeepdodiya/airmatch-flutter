#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${API_BASE_URL:?Set API_BASE_URL to your staging API, e.g. https://airmatch-api-staging.onrender.com}"

flutter run \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL="$API_BASE_URL" \
  "$@"
