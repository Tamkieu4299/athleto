# Webapp

The community website for one tennis club. Laptop layout first, same pages in a phone browser.

This is the primary client for the tennis community product.

**One command** (from repo root — starts backend via Docker, installs npm deps, runs Vite):

```bash
./scripts/run-community-web.sh
```

- **Backend:** `infra/docker-compose.yml` — one API container, **light stack** (no Redis/Kafka/DB). http://127.0.0.1:8000
- **Webapp:** http://127.0.0.1:5174 (Vite proxies `/api` to the API)

Requires Docker running. **Ctrl+C** stops Vite and the backend container. `KEEP_DOCKER=1` leaves the container up.

**Backend only:**

```bash
cd infra && docker compose up --build
```

Demo accounts from seed: **sarah.chen@gmail.com** / `password123` (club organizer). Visitors need no login for standings.

The dev server uses port 5174 by default.

Plan: `specs/tennis-community-web/plan.md`.
