# Tasks: Event-Driven Concurrency — Match Registration & Venue Booking

**Input**: Design documents from `/specs/006-event-driven-concurrency/` and
implementation plan at `/.claude/plans/eventual-sprouting-kazoo.md`

**Prerequisites**: spec.md (required), plan (approved)

**Tests**: Concurrent load tests defined in spec SC-001 through SC-006.

**Organization**: Tasks grouped by implementation tier so each tier can be
validated independently before the next is built on top of it.

## Format: `[ID] [P?] [Tier] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Tier]**: Which architecture tier this belongs to
- Include exact file paths in descriptions

---

## Phase 1: Infrastructure & Dependencies

**Purpose**: Add Redis, Kafka, and worker containers to the stack and wire
new Python dependencies before any application code changes.

**Checkpoint**: `docker compose up` brings all 8 services up cleanly with
Redis on 6379 and Kafka on 9092.

- [ ] T001 Add `redis[hiredis]>=5.0` and `aiokafka>=0.11` to `[project].dependencies` in `backend/pyproject.toml`
- [ ] T002 [P] Update pip install line in `infra/Dockerfile` to include `redis[hiredis]` and `aiokafka`
- [ ] T003 [P] Add `redis:7.2-alpine` service with AOF persistence and `bitnami/kafka:3.7` KRaft service to `infra/docker-compose.yml`
- [ ] T004 [P] Add `match-worker` and `booking-worker` Docker Compose services pointing to `worker_entrypoint.py` with `restart: on-failure` in `infra/docker-compose.yml`
- [ ] T005 [P] Mount `002_event_driven_tables.sql` into Postgres `/docker-entrypoint-initdb.d/` in `infra/docker-compose.yml`

---

## Phase 2: Database Migration

**Purpose**: Add proper relational tables needed for atomic SQL mutations and
transaction tracking. Must be applied before any Tier 3 worker code runs.

**Checkpoint**: `sessions`, `session_participants`, and `outbox_transactions`
tables exist in Postgres with correct constraints and indexes.

- [ ] T006 Create migration file `backend/contracts/postgres/migrations/002_event_driven_tables.sql` with `sessions` table (including `joined_count` column), `session_participants` table (with UNIQUE on `session_id, user_id`), and `outbox_transactions` table (with status, failure_reason, indexes)

---

## Phase 3: Core Layer — Redis & Kafka Clients

**Purpose**: Implement the async singleton clients that all services and
workers depend on. No application logic here — pure infrastructure wrappers.

**Checkpoint**: Both clients can connect in isolation and are importable
without side effects.

- [ ] T007 Create `backend/app/core/redis_client.py` with `get_redis()` async pool singleton and `close_redis()` shutdown hook
- [ ] T008 [P] Create `backend/app/core/kafka_client.py` with `get_producer()` async producer singleton, topic constants, `produce()` helper, and `close_producer()` shutdown hook
- [ ] T009 [P] Add `redis_url`, `kafka_bootstrap_servers`, and `kafka_consumer_group_id` fields to `Settings` class in `backend/app/core/settings.py`

---

## Phase 4: Event Schemas

**Purpose**: Define all Pydantic event models used by both producers
(services) and consumers (workers). No business logic.

**Checkpoint**: All six event classes are importable and instantiable with
correct field defaults.

- [ ] T010 Create `backend/app/events/__init__.py` (empty package marker)
- [ ] T011 [P] Create `backend/app/events/schemas.py` with all six event models: `UserJoinRequestedEvent`, `VenueBookRequestedEvent`, `MatchRegistrationConfirmedEvent`, `VenueBookingConfirmedEvent`, `MatchRegistrationFailedEvent`, `VenueBookingFailedEvent` — each with auto-generated `event_id` (uuid4) and `occurred_at` (ISO timestamp)

---

## Phase 5: Tier 1 — Service Layer (Redis Edge Filter)

**Purpose**: Replace synchronous capacity/overlap checks with Redis atomic
operations. API endpoints now return 202 instead of 200.

**Checkpoint**: `POST /sessions/{id}/join` returns 202 + tracking_id. Redis
counter decrements. `POST /bookings` returns 202 + tracking_id. Redis lock is
set.

- [ ] T012 Add `AcceptedResponse` and `TransactionStatusResponse` models to `backend/app/api/v1/schemas.py`
- [ ] T013 [P] Replace `join_session()` in `backend/app/services/session_service.py` with async 3-tier version: Lua slot check → outbox write → Kafka produce → return AcceptedResponse. Include `LUA_SLOT_DECR` script and cold-Redis fallback path.
- [ ] T014 [P] Replace `create_booking()` in `backend/app/services/booking_service.py` with async 3-tier version: Redis `SET NX PX` lock → outbox write → Kafka produce → return AcceptedResponse
- [ ] T015 [P] Update `POST /{session_id}/join` in `backend/app/api/v1/sessions.py` to `async def`, return `AcceptedResponse`, `status_code=202`
- [ ] T016 [P] Update `POST /bookings` in `backend/app/api/v1/bookings.py` to `async def`, return `AcceptedResponse`, `status_code=202`

---

## Phase 6: Transaction Polling Endpoint

**Purpose**: Give clients a stable endpoint to poll async operation status.

**Checkpoint**: `GET /api/v1/transactions/{tracking_id}` returns correct
status JSON after a join or booking request.

- [ ] T017 Create `backend/app/api/v1/transactions.py` with `GET /{tracking_id}` endpoint querying `outbox_transactions` by ID (auth required, returns 404 if not found)
- [ ] T018 [P] Register `transactions.router` in `backend/app/api/v1/router.py`

---

## Phase 7: App Lifespan — Startup & Shutdown

**Purpose**: Wire Redis + Kafka lifecycle into FastAPI lifespan and seed
Redis slot counters for all seeded sessions on startup.

**Checkpoint**: App starts cleanly with Redis + Kafka connected. All seeded
sessions have `session:{id}:slots` keys in Redis.

- [ ] T019 Update `lifespan()` in `backend/app/main.py` to call `get_redis()` and `get_producer()` on startup, seed slot counters for all sessions in `store.sessions` using `SET NX`, and call `close_redis()` + `close_producer()` on shutdown

---

## Phase 8: Tier 3 — Background Workers

**Purpose**: Implement Kafka consumers that execute atomic DB mutations,
handle compensation, and emit secondary events.

**Checkpoint**: Workers start, consume events, write to DB, update
`outbox_transactions`, and compensate Redis on DB failure.

- [ ] T020 Create `backend/app/workers/__init__.py` (empty package marker)
- [ ] T021 [P] Create `backend/app/workers/base_worker.py` with abstract `BaseWorker` class: aiokafka consumer loop with `enable_auto_commit=False`, manual offset commit only after successful `handle()`, 1-second retry sleep on exception
- [ ] T022 [P] Create `backend/app/workers/match_registration_worker.py` with `MatchRegistrationWorker`: idempotency guard (`SELECT ... FOR UPDATE`), atomic CTE SQL (INSERT participant + UPDATE joined_count), compensation path (`INCR` Redis + mark failed + emit `MatchRegistrationFailedEvent`), success path (mark confirmed + emit `MatchRegistrationConfirmedEvent`)
- [ ] T023 [P] Create `backend/app/workers/venue_booking_worker.py` with `VenueBookingWorker`: idempotency guard, atomic `INSERT ... WHERE NOT EXISTS` overlap check, compensation path (`DEL` Redis lock + mark failed + emit `VenueBookingFailedEvent`), success path (mark confirmed + `DEL` lock + emit `VenueBookingConfirmedEvent`)

---

## Phase 9: Worker Entrypoint & Deployment

**Purpose**: Create the CLI entrypoint used by the Docker worker containers.

**Checkpoint**: `python worker_entrypoint.py match` and
`python worker_entrypoint.py booking` both start consuming from their
respective Kafka topics.

- [ ] T024 Create `backend/worker_entrypoint.py` CLI script that accepts `match` or `booking` argument and calls `asyncio.run(WorkerClass().run())`

---

## Phase 10: Verification

**Purpose**: End-to-end validation across all tiers.

**Checkpoint**: All six success criteria (SC-001 through SC-006) in
`spec.md` pass.

- [ ] T025 Verify `docker compose up` starts all 8 services (backend, match-worker, booking-worker, postgres, mongo, elasticsearch, redis, kafka) without errors
- [ ] T026 [P] Run concurrent join test: 10 simultaneous `POST /sessions/{id}/join` on a capacity-1 session — verify exactly 1 `confirmed`, 9 `failed` in `outbox_transactions`
- [ ] T027 [P] Run concurrent booking test: 5 simultaneous `POST /bookings` for same court+timeslot — verify exactly 1 `confirmed`, 4 rejected (mix of Redis lock rejections and DB overlap failures)
- [ ] T028 [P] Run compensation test: manually set `joined_count = capacity` before worker processes → verify Redis `INCR` and transaction `failed`
- [ ] T029 [P] Run idempotency test: replay the same Kafka message twice → verify only 1 participant row exists in `session_participants`

---

## Dependencies & Execution Order

### Phase Dependencies

```
Phase 1 (Infrastructure)
  └─► Phase 2 (DB Migration)
        └─► Phase 3 (Core Clients)
              ├─► Phase 4 (Event Schemas)   [P]
              ├─► Phase 5 (Service Layer)   [P] — depends on Phase 4
              ├─► Phase 6 (Transactions API)[P] — depends on Phase 2
              └─► Phase 7 (Lifespan)        [P]
                    └─► Phase 8 (Workers) — depends on Phases 2, 3, 4
                          └─► Phase 9 (Entrypoint)
                                └─► Phase 10 (Verification)
```

### Parallel Opportunities

- T001–T005: All Phase 1 tasks run in parallel (different files)
- T007–T009: Phase 3 tasks run in parallel (different files)
- T010–T011: Phase 4 tasks run in parallel
- T013–T016: Phase 5 tasks run in parallel after T012 (schemas)
- T017–T018: Phase 6 tasks run in parallel
- T021–T023: Phase 8 worker files run in parallel
- T026–T029: Verification tests run in parallel

### Critical Path

T001 → T003 → T006 → T007 → T009 → T013 → T019 → T021 → T024 → T025

---

## Implementation Strategy

### Tier-by-Tier Delivery

1. **Infra first**: Bring Redis and Kafka online before writing application code
2. **Schema second**: Apply DB migration so workers have a target to write to
3. **Core clients third**: Validate Redis and Kafka connectivity in isolation
4. **Tier 1 (API path)**: The 202 response path with Redis check — testable without workers
5. **Tier 3 (Workers)**: Add consumers that process the queued events
6. **Verify end-to-end**: Run concurrent tests against the full stack

### Rollback Safety

Each tier is independently testable. If Phase 8 workers are not yet deployed,
the API will still accept requests and queue them in Kafka. Workers can be
added later without downtime. The `outbox_transactions` table will accumulate
`pending` rows until workers start, then drain.
