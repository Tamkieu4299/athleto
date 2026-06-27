# Sports Social App

Sports Social is a mobile/web application for social sports discovery, session hosting, court booking, and coach/venue workspaces.

## Repository Layout

- `backend/` - FastAPI backend
- `mobile/flutter_app/` - Flutter mobile app
- `web/dashboard/` - React dashboard
- `infra/` - Docker runtime files

## Prerequisites

- Python 3.11+
- Flutter SDK
- Docker, if you want to run the backend stack that way

Verify your toolchain:

```bash
flutter --version
dart --version
flutter doctor
```

## Run the backend locally

From the repository root:

```bash
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The backend uses an in-memory domain store by default, so the API remains usable without provisioning PostgreSQL, MongoDB, or Elasticsearch.

## Run the backend with Docker

From the repository root:

```bash
cd infra
docker compose up
```

Keep the API reachable on port `8000`.

## Run the Flutter app

The Flutter client reads the backend URL at compile time through `API_BASE_URL`.

### Android emulator

```bash
cd mobile/flutter_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

### iOS simulator

```bash
cd mobile/flutter_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
flutter run --dart-define=API_BASE_URL=http://localhost:8000
```

### Physical device

Use your machine's LAN IP address instead of `localhost`.

```bash
cd mobile/flutter_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://YOUR_MACHINE_IP:8000
```

### Flutter web

```bash
cd mobile/flutter_app
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

## Build release artifacts

Android APK:

```bash
cd mobile/flutter_app
flutter build apk --release --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

iOS:

```bash
cd mobile/flutter_app
flutter build ios --release --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

## Common issues

- If the app only shows fallback/demo data, the backend is not reachable or `API_BASE_URL` is wrong.
- Android emulators must use `http://10.0.2.2:8000`, not `localhost`.
- Physical devices must use your machine's LAN IP address.
- If Flutter behaves oddly after changing dependencies, run:

```bash
flutter clean
flutter pub get
```

## Backend Notes

For backend-only setup details, see [backend/README.md](backend/README.md).

## Admin account
- Email: admin@sportssocial.app
- Password: Admin@123!
