#!/usr/bin/env bash
# AirMatch — Firebase setup helper
# Run from the flutter/ directory: ./scripts/setup_firebase.sh

set -e

export PATH="$PATH:$HOME/.pub-cache/bin"

echo "=== AirMatch Firebase Setup ==="
echo ""

if ! command -v firebase &>/dev/null; then
  echo "Installing Firebase CLI..."
  npm install -g firebase-tools
fi

if ! command -v flutterfire &>/dev/null; then
  echo "Installing FlutterFire CLI..."
  dart pub global activate flutterfire_cli
  export PATH="$PATH:$HOME/.pub-cache/bin"
fi

echo "Firebase CLI:    $(firebase --version)"
echo "FlutterFire CLI: $(flutterfire --version)"
echo ""

if ! firebase login:list 2>&1 | grep -q "Logged in"; then
  echo "Step 1: Log in to Firebase (browser will open)"
  firebase login
fi

echo ""
echo "Step 2: Configure Flutter + Firebase (creates firebase_options.dart, google-services.json, etc.)"
cd "$(dirname "$0")/.."
flutterfire configure \
  --project=airmatch \
  --platforms=android,ios \
  --android-package-name=com.jaydeep.airmatch \
  --ios-bundle-id=com.jaydeep.airmatch \
  --yes 2>/dev/null || flutterfire configure

echo ""
echo "Step 3: Enable auth in Firebase Console"
echo "  → Authentication → Sign-in method → Enable Google + Email/Password"
echo ""
echo "Step 4 (backend): Download service account JSON"
echo "  → Project Settings → Service accounts → Generate new private key"
echo "  → Save as: ../backend/serviceAccountKey.json"
echo "  → In backend/.env set: GOOGLE_APPLICATION_CREDENTIALS=./serviceAccountKey.json"
echo "  → Set SKIP_AUTH=false (or remove SKIP_AUTH line)"
echo ""
echo "Done! Run: flutter run"
