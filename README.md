# Athleto

Athleto is a sports social ecosystem that connects players, coaches, venue owners, and court managers in one platform. Players discover matches, book courts, and track their competitive scene. Coaches host classes and training sessions. Venue owners manage courts, bookings, and availability.

## User Personas

### Player (standard_user)
The core user. Plays sports, joins sessions, books courts, and connects with other athletes.

### Coach
Trains players. Creates a workspace to publish classes and host training sessions with attendees.

### Court Manager / Venue Owner (court_manager, venue_owner)
Operates physical venues. Manages court inventory, opening hours, pricing, bookings, and posts updates for players.

### Admin
System-wide control. Full access to all features including venue creation and booking management.

## Features by Persona

### All Users
- **Auth** — Register, login, JWT-based sessions
- **Profile** — Display name, bio, avatar, sports preferences, stats
- **Feed / Discovery Hub** — Browse open matches, athlete highlights, trending clubs
- **Search / Explore** — Geo-search courts by location, sport, surface, price, availability
- **Sessions** — Create or join matches, clubs, and classes
- **Court Booking** — Browse courts, check time slots, book and pay
- **Chat** — Real-time conversation per session
- **Reviews** — Rate and review courts and sessions
- **Notifications** — Booking confirmations, session updates, alerts

### Player (standard_user)
All of the above, plus:
- **Join Matches** — Find and join open sessions by sport, skill level, and location
- **Book Courts** — Pick a date, choose a time slot, confirm booking
- **Write Reviews** — Rate courts after booking, leave session feedback
- **Daily Missions** — Track XP and achievement progress
- **Media Timeline** — Share highlights and training clips

### Coach
All Player features, plus:
- **Coach Workspace** — Dedicated space for managing training operations
- **Classes** — Publish reusable training blocks (sport, skill level, description)
- **Host Sessions** — Create sessions with manual approval for controlled enrollment

### Court Manager / Venue Owner
All Player features, plus:
- **Manager Dashboard** — Stats overview (venues, courts, bookings, pending approvals)
- **Venue Management** — Create and edit venues (name, address, phone, description, images)
- **Court Management** — Create and edit courts (sport, surface, price, opening hours, images)
- **Booking Management** — Confirm or decline pending bookings, view booking history
- **Court Blocks** — Block time slots for maintenance, renovation, events, or weather
- **Court Posts** — Publish updates and announcements visible on court detail pages

### Admin
All features. Additionally:
- **System Control** — Full access to all endpoints and management functions
- **User Oversight** — Can manage any venue, court, or booking across the platform

## Repository Layout

- `backend/` — FastAPI backend (52 API endpoints)
- `webapp/` — community website (build this now)
- `mobile/flutter_app/` — Flutter app (later)
- `web/dashboard/` — venue operator dashboard
- `infra/` — Docker runtime files

## Prerequisites

- Python 3.11+
- Flutter SDK
- Docker, if you want to run the backend stack that way

```bash
flutter --version
dart --version
flutter doctor
```

## Run the backend locally

```bash
cd backend
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

The backend uses an in-memory domain store by default, so the API remains usable without provisioning PostgreSQL, MongoDB, or Elasticsearch.

## Run the backend with Docker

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

- If the app shows empty screens, the backend is not reachable or `API_BASE_URL` is wrong.
- Android emulators must use `http://10.0.2.2:8000`, not `localhost`.
- Physical devices must use your machine's LAN IP address.
- If Flutter behaves oddly after changing dependencies, run:

```bash
flutter clean
flutter pub get
```

## Backend Notes

For backend-only setup details, see [backend/README.md](backend/README.md).

## Test Accounts

All accounts use password: `password123`

| User | Email | Role | Notes |
|------|-------|------|-------|
| Marcus Johnson | marcus.johnson@gmail.com | court_manager | Owns Brooklyn Tennis Club & Sunset Park Sports Complex |
| Sarah Chen | sarah.chen@gmail.com | standard_user | Tennis player, USTA 4.5 |
| Diego Rivera | diego.rivera@gmail.com | standard_user | Basketball player |
| Emma Williams | emma.williams@gmail.com | coach | Tennis coach, runs Emma Tennis Academy |
| James Park | james.park@gmail.com | standard_user | Multi-sport enthusiast |

Admin account (seeded from .env):

| User | Email | Role | Password |
|------|-------|------|----------|
| Admin | admin@sportssocial.app | admin | Admin@123! |
