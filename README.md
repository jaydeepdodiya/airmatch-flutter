# AirMatch — Flutter App

Mobile client for the AirMatch airport traveler matching platform.

**Backend repo:** [airmatch-backend](https://github.com/jaydeepdodiya/airmatch-backend)  
**PRD:** [docs/PRD.md](docs/PRD.md)

## Architecture

Clean Architecture with BLoC:

```
presentation (BLoC + UI) → domain (entities, use cases) → data (API, models)
```

## Firebase setup

Tools required (already installed on this machine):

| Tool | Purpose | Install command |
|------|---------|-----------------|
| Firebase CLI | Manage Firebase project | `npm install -g firebase-tools` |
| FlutterFire CLI | Generate `firebase_options.dart` | `dart pub global activate flutterfire_cli` |

Add FlutterFire to your PATH (add to `~/.zshrc` once):

```bash
export PATH="$PATH:$HOME/.pub-cache/bin"
```

### Configure (you run these in Terminal)

```bash
cd flutter

# 1. Log in (opens browser)
firebase login

# 2. Link Flutter app to your Firebase project
flutterfire configure
# Select your project, enable Android + iOS

# 3. In Firebase Console → Authentication → Sign-in method:
#    Enable "Google" and "Email/Password"
```

Or use the helper script:

```bash
cd flutter
./scripts/setup_firebase.sh
```

### Backend (after Flutter is configured)

1. Firebase Console → Project Settings → Service accounts → **Generate new private key**
2. Save as `backend/serviceAccountKey.json` (gitignored)
3. In `backend/.env`:
   ```
   GOOGLE_APPLICATION_CREDENTIALS=./serviceAccountKey.json
   SKIP_AUTH=false
   ```

### Android SHA-1 (required for Google Sign-In)

```bash
cd flutter/android && ./gradlew signingReport
# Copy SHA-1 → Firebase Console → Project Settings → Your Android app → Add fingerprint
```

## Run

```bash
# Terminal 1 — start backend first
cd ../backend && npm run dev

# Terminal 2 — Flutter app
flutter pub get
flutter run
```

### Android emulator API URL

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000
# or
./scripts/run_dev.sh
```

## Environments (`APP_ENV` + `API_BASE_URL`)

| Environment | Script | Notes |
|-------------|--------|-------|
| development | `./scripts/run_dev.sh` | Default localhost API |
| staging | `API_BASE_URL=https://... ./scripts/run_staging.sh` | Pre-prod smoke test |
| production | `API_BASE_URL=https://... ./scripts/run_prod.sh` | Validates remote API (no localhost) |

Cursor/VS Code launch configs: `.vscode/launch.json`

### Release builds

```bash
# Android APK
API_BASE_URL=https://YOUR-API.onrender.com ./scripts/build_android_release.sh

# iOS (then Archive in Xcode)
API_BASE_URL=https://YOUR-API.onrender.com ./scripts/build_ios_release.sh
```

Production builds call `ApiConfig.validate()` — they **fail fast** if `API_BASE_URL` still points at localhost.

## Store assets checklist

Before submitting to App Store / Play Store:

| Asset | Spec |
|-------|------|
| App icon | 1024×1024 PNG (no alpha for iOS) |
| Android feature graphic | 1024×500 |
| Screenshots | Phone: min 2 per platform (login, home/trips, matches, chat) |
| Privacy policy URL | Required for apps with auth + location |
| Short description | ~80 chars — airport ride-share matching |
| Firebase | Production `google-services.json` / `GoogleService-Info.plist` from same project |

## Release PR (development → main)

```bash
git checkout development && git pull
flutter test && flutter analyze lib
gh pr create --base main --head development --title "Release: v1.0.0"
```

CI: `.github/workflows/ci.yml` runs `flutter test` + `flutter analyze lib` on every PR.

## Git workflow

| Branch | Purpose |
|--------|---------|
| `main` | Stable, production-ready code |
| `development` | Active feature work — **branch from here** |

```bash
git checkout development
git pull origin development
# make changes...
git add .
git commit -m "feat: your change"
git push origin development
# Open PR: development → main when ready
```

**Repo:** [github.com/jaydeepdodiya/airmatch-flutter](https://github.com/jaydeepdodiya/airmatch-flutter)

## Tests

```bash
flutter test
```

## Phase 0 features

- Splash → Home flow
- API health check card
- Create trip intent
- List active trips
- Find matches for a trip
