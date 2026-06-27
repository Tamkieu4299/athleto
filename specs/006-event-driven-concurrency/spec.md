# Feature Specification: Event-Driven Concurrency — Match Registration & Venue Booking

**Feature Branch**: `006-event-driven-concurrency`

**Created**: 2026-06-27

**Status**: Draft

**Input**: User description: "Implement a 3-tier event-driven architecture to handle high-concurrency match slot registration and venue court booking using Redis, Kafka, and atomic database mutations with self-healing compensation."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Concurrent match slot registration without overselling (Priority: P1)

As a user, I need to join a match session with limited capacity so that the
system guarantees no more participants are accepted than the session allows,
even when many users attempt to join at the same time.

**Why this priority**: Overselling capacity is the most damaging concurrency
bug — it directly corrupts game sessions and erodes user trust. This is the
core correctness requirement.

**Independent Test**: Send N simultaneous join requests to a session with
capacity M where N > M. Verify exactly M are confirmed and N - M are rejected.

**Acceptance Scenarios**:

1. **Given** a session with 1 remaining slot and 10 simultaneous join requests,
   **When** all requests arrive concurrently, **Then** exactly 1 request is
   accepted and 9 are rejected with a capacity-full response.
2. **Given** a join request for a session with available slots, **When** the
   request is accepted, **Then** the system responds with HTTP 202 and a
   tracking ID immediately without waiting for the database write to complete.
3. **Given** a tracking ID from a successful join request, **When** the client
   polls the transaction status endpoint, **Then** the status transitions from
   `pending` to `confirmed` once the background worker completes persistence.
4. **Given** a join request accepted by the in-memory filter but rejected by
   the database due to a capacity race, **When** the worker detects the failure,
   **Then** the slot counter is restored and the transaction status is set to
   `failed` with an explanatory reason.

---

### User Story 2 — Exclusive court time slot booking without double-booking (Priority: P1)

As a user, I need to book a court for a specific time slot so that I am
guaranteed exclusive use of that slot, even when other users attempt to book
the same slot simultaneously.

**Why this priority**: Double-booking a physical court is an operational failure
that cannot be resolved digitally — it must be prevented, not corrected.

**Independent Test**: Send N simultaneous booking requests for the same
court and time window. Verify exactly 1 is confirmed and N - 1 are rejected.

**Acceptance Scenarios**:

1. **Given** an available court time slot and 5 simultaneous booking requests,
   **When** all requests arrive at the same time, **Then** exactly 1 booking is
   confirmed and 4 are rejected before reaching the database.
2. **Given** a booking request for an available slot, **When** the distributed
   lock is acquired, **Then** the system responds with HTTP 202 and a tracking
   ID without waiting for the database write.
3. **Given** a booking confirmed at the database layer, **When** the worker
   completes persistence, **Then** the Redis lock is released and downstream
   services (notifications) are triggered asynchronously.
4. **Given** a booking accepted by the lock layer but found to overlap an
   existing confirmed booking at the database, **When** the worker detects the
   conflict, **Then** the lock is released, the transaction is marked `failed`,
   and no booking record is written.

---

### User Story 3 — Transaction status polling for async operations (Priority: P2)

As a client application, I need to poll the status of an asynchronous
registration or booking request so that I can display accurate feedback to the
user without blocking the UI thread.

**Why this priority**: The system returns 202 immediately, so the client must
have a reliable way to know when the operation completes or fails.

**Independent Test**: After receiving a 202 with a tracking ID, poll the
transactions endpoint until a terminal status is received.

**Acceptance Scenarios**:

1. **Given** a tracking ID in `pending` status, **When** the client polls the
   transactions endpoint, **Then** it receives the current status and a
   `failure_reason` field that is null until a failure occurs.
2. **Given** a tracking ID that does not belong to the requesting user,
   **When** the client queries it, **Then** the system returns 404.
3. **Given** a tracking ID in a terminal state (`confirmed` or `failed`),
   **When** polled again, **Then** the response is stable and does not change.

---

### User Story 4 — System self-heals Redis state when database rejects a write (Priority: P2)

As a platform operator, I need the system to automatically restore consistency
between the Redis in-memory state and the database truth when the database
rejects a previously accepted operation, so that the system does not
permanently lock out valid requests due to phantom decrements or stale locks.

**Why this priority**: Without compensation, a database rejection leaves Redis
with a count that is lower than the real remaining capacity, permanently
blocking future valid users.

**Independent Test**: Manually corrupt `joined_count` in the database to equal
`capacity` after a join request passes the Redis filter. Verify the worker
increments the Redis counter back and marks the transaction `failed`.

**Acceptance Scenarios**:

1. **Given** the database write fails for a match registration, **When** the
   worker executes compensation, **Then** the Redis slot counter is incremented
   back to its pre-request value.
2. **Given** the database write fails for a venue booking, **When** the worker
   executes compensation, **Then** the Redis distributed lock key is deleted.
3. **Given** a worker that restarts mid-flight on a `processing` transaction,
   **When** the worker restarts and reprocesses the same Kafka message, **Then**
   the idempotency guard prevents a duplicate database write.

---

### Edge Cases

- What happens when Redis is unavailable at request time?
- What happens when Kafka is unavailable after the Redis check passes?
- What happens when a worker is killed between committing to the database and
  releasing the Redis lock?
- What happens when the same Kafka message is delivered more than once?
- What happens when `joined_count` and the Redis counter drift due to a
  missed compensation?
- What happens when a session is cancelled while join requests are in flight?

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST reject match join requests atomically at the
  in-memory layer when no slots remain, without calling downstream services.
- **FR-002**: System MUST reject venue booking requests atomically at the
  in-memory layer when the exact court-date-timeslot combination is already
  being processed.
- **FR-003**: System MUST respond with HTTP 202 and a unique tracking ID
  to all requests that pass the in-memory filter layer.
- **FR-004**: System MUST write a transaction record synchronously before
  producing the Kafka event so that the tracking ID is queryable immediately.
- **FR-005**: System MUST persist match registration using an atomic SQL
  mutation that increments `joined_count` only if it remains below `capacity`.
- **FR-006**: System MUST persist venue bookings using an atomic SQL insert
  that aborts if a confirmed booking overlaps the requested time window.
- **FR-007**: System MUST restore the Redis slot counter when a match
  registration fails at the database layer.
- **FR-008**: System MUST release the Redis distributed lock when a venue
  booking fails at the database layer.
- **FR-009**: System MUST emit secondary domain events after successful
  persistence to trigger notifications and other side-effect services.
- **FR-010**: System MUST provide a transaction status endpoint that returns
  the current state of any tracked operation by ID.
- **FR-011**: Workers MUST be idempotent — reprocessing the same Kafka
  message must not produce duplicate database writes.
- **FR-012**: System MUST degrade gracefully if Redis is unavailable by
  falling back to a synchronous in-memory capacity check.

### Key Entities *(include if feature involves data)*

- **OutboxTransaction**: A durable record of every async operation, tracking
  its lifecycle from `pending` through `confirmed` or `failed`.
- **Session** (extended): Gains a `joined_count` column for atomic SQL
  increment operations.
- **SessionParticipant** (extended): Gains a unique constraint on
  `(session_id, user_id)` to enforce idempotency at the database layer.
- **Booking** (existing): Used by the venue booking worker for overlap-safe
  atomic inserts.
- **Redis Slot Counter**: An integer stored as `session:{id}:slots`,
  representing remaining capacity for a session.
- **Redis Distributed Lock**: A key stored as
  `venue:{venue_id}:{court_id}:{date}:{timeslot}` with a TTL, representing
  an in-flight booking claim on that slot.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Under concurrent load, `joined_count` in the database never
  exceeds `capacity` for any session.
- **SC-002**: Under concurrent load, no two confirmed bookings share the same
  court, date, and overlapping time window.
- **SC-003**: Every request that passes the in-memory filter receives a 202
  response within the API's normal latency budget (no DB wait).
- **SC-004**: Every `OutboxTransaction` that enters `processing` eventually
  reaches a terminal state (`confirmed` or `failed`) even if the worker
  restarts mid-flight.
- **SC-005**: After a database rejection, the Redis state is restored within
  one worker processing cycle.
- **SC-006**: Downstream side-effect services (notifications) are triggered
  only after successful database persistence, never before.

---

## Assumptions

- Redis is a soft dependency — the system degrades to synchronous checks if
  Redis is unavailable, accepting a lower throughput ceiling.
- Kafka is a hard dependency for the async path — the API returns 503 if the
  producer cannot connect after a startup grace period.
- The database is the system of record — Redis and Kafka state are derived
  from it and can be reconstructed after a flush or restart.
- Workers run as separate processes from the API server so that a worker
  failure does not affect request handling.
- The client is responsible for polling the transaction status endpoint — the
  system does not push status updates proactively in this iteration.
- Time slots for venue bookings are modelled at 30-minute granularity for
  the purpose of the distributed lock key.
