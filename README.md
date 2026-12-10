# Tennis community web

A public site for one tennis **club**: seasonal **standings**, member pages, claims, and a club notice. Laptop-first layout, usable in a phone browser.

**Product spec:** [`specs/tennis-community-web/spec.md`](specs/tennis-community-web/spec.md)  
**Roadmap:** [`specs/tennis-community-web/plan.md`](specs/tennis-community-web/plan.md)  
**Vocabulary:** [`GLOSSARY.md`](GLOSSARY.md)

## Repository layout

| Path | Role |
| --- | --- |
| `webapp/` | React community client (Vite, Tailwind) |
| `backend/` | FastAPI — auth, profiles, club ladder API |
| `infra/` | Docker image for the API (`LIGHT_STACK`) |
| `docs/adr/` | Product and architecture decisions |
| `scripts/run-community-web.sh` | One command to run API + webapp locally |

## Run locally

Requires [Docker](https://www.docker.com/) for the API.

```bash
./scripts/run-community-web.sh
```

- Site: http://127.0.0.1:5174  
- API: http://127.0.0.1:8000 (proxied from the webapp as `/api`)

**Demo organizer:** `sarah.chen@gmail.com` / `password123`

**API only:**

```bash
cd infra && docker compose up --build
```

**Webapp only** (if the API is already on :8000):

```bash
cd webapp && npm install && npm run dev
```

## Phase

Current work implements **Phase 1 — the ladder** (see plan). Tournaments, stories, albums, and the native app are out of scope until later specs exist.