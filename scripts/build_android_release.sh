#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${API_BASE_URL:?Set API_BASE_URL to your production API}"

flutter build apk --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL="$API_BASE_URL"

echo "APK: build/app/outputs/flutter-apk/app-release.apk"
