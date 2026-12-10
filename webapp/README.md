# Webapp

The community website for one tennis club. Laptop layout first, same pages in a phone browser.

This is the client to build now. The Flutter app in `mobile/` waits.

```bash
npm install
npm run dev
```

Start the API from `backend/` (port 8000). Vite proxies `/api` to the backend.

```bash
cd backend && source .venv/bin/activate && uvicorn app.main:app --reload
```

Demo accounts from seed: **sarah.chen@gmail.com** / `password123` (club organizer). Visitors need no login for standings.

The dev server uses port 5174 so it does not collide with `web/dashboard`.

Plan: `specs/009-tennis-community-web/plan.md`.
