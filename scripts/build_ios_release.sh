#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

: "${API_BASE_URL:?Set API_BASE_URL to your production API}"

flutter build ipa --release \
  --dart-define=APP_ENV=production \
  --dart-define=API_BASE_URL="$API_BASE_URL"

echo "Open ios/Runner.xcworkspace in Xcode → Product → Archive for App Store upload"
