#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "Starting Firebase Auth Emulator on port 9099 (UI: http://localhost:4000)"
firebase emulators:start --only auth
