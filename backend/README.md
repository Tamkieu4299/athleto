# Sports Social App

This repository contains:

- `backend/` - FastAPI backend
- `mobile/flutter_app/` - Flutter mobile app
- `web/dashboard/` - React dashboard

## Prerequisites

- Python 3.11+
- Flutter SDK
- Docker, if you want to run the supporting services that way
- A running backend API before starting the Flutter app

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

The backend uses an in-memory domain store by default, so the API works even
without provisioning PostgreSQL, MongoDB, or Elasticsearch.

## Run the backend with Docker

From the repository root:

```bash
cd infra
docker compose up
```

If you use Docker, keep the backend API reachable on port `8000`.

## Run the Flutter app

The Flutter client reads the backend URL at compile time using
`API_BASE_URL`.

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

## Build a release artifact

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

- If the app only shows fallback/demo data, the backend is not reachable or
  `API_BASE_URL` is wrong.
- Android emulators must use `http://10.0.2.2:8000`, not `localhost`.
- Physical devices must use your machine's LAN IP address.
- If Flutter still behaves oddly after changing dependencies, try:

```bash
flutter clean
flutter pub get
```
