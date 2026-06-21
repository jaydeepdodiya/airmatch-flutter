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
```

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
