# Backend

FastAPI service for the tennis community site: **club** ladder APIs, **auth**, and **profiles** (for login and claim avatars).

Data for the ladder is **in-memory** with seed data (`club_seed`, `seed`, admin user). Set `LIGHT_STACK=true` (see `.env.community.example`) so startup skips Redis, Kafka, and external DB mirrors.

## Run with Docker (recommended)

From repo root:

```bash
cd infra && docker compose up --build
```

Or use `./scripts/run-community-web.sh` to also start the webapp.

## Run without Docker

```bash
cd backend
python3 -m venv .venv && source .venv/bin/activate
pip install -e ".[db,dev]"
cp .env.community.example .env
export $(grep -v '^#' .env | xargs)
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

## Tests

```bash
source .venv/bin/activate
pytest tests/test_club_standings.py
```