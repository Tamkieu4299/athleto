# Docker

Single service: **backend** API with `LIGHT_STACK` (no Redis, Kafka, Postgres, Mongo, or Elasticsearch).

```bash
docker compose up --build
```

Environment: `backend/.env.community.example`.

From repo root, `./scripts/run-community-web.sh` starts this container and the Vite webapp.