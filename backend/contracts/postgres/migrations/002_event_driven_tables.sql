-- Migration 002: Event-Driven Concurrency Tables
-- Adds sessions, session_participants, and outbox_transactions tables
-- required by the 3-tier Redis/Kafka event-driven architecture.

CREATE TABLE IF NOT EXISTS sessions (
    id              TEXT PRIMARY KEY,
    host_user_id    TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    workspace_type  TEXT NOT NULL,
    context_id      TEXT,
    title           TEXT NOT NULL,
    sport_type      TEXT NOT NULL,
    skill_level     TEXT NOT NULL,
    location        JSONB NOT NULL DEFAULT '{}'::jsonb,
    starts_at       TIMESTAMPTZ NOT NULL,
    ends_at         TIMESTAMPTZ NOT NULL,
    capacity        INT NOT NULL CHECK (capacity > 0),
    joined_count    INT NOT NULL DEFAULT 0 CHECK (joined_count >= 0),
    approval_mode   TEXT NOT NULL DEFAULT 'auto_accept',
    status          TEXT NOT NULL DEFAULT 'published',
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS session_participants (
    id               TEXT PRIMARY KEY,
    session_id       TEXT NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
    user_id          TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    participant_role TEXT NOT NULL DEFAULT 'attendee',
    join_status      TEXT NOT NULL DEFAULT 'pending',
    joined_at        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (session_id, user_id)
);

-- Outbox / transaction tracking table.
-- Every async operation (join, booking) writes a row here before producing
-- to Kafka. Workers update the status when processing completes or fails.
CREATE TABLE IF NOT EXISTS outbox_transactions (
    id             TEXT PRIMARY KEY,
    event_type     TEXT NOT NULL,
    aggregate_id   TEXT NOT NULL,
    user_id        TEXT NOT NULL,
    payload        JSONB NOT NULL DEFAULT '{}'::jsonb,
    status         TEXT NOT NULL DEFAULT 'pending',
    failure_reason TEXT,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_sessions_host            ON sessions(host_user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_status          ON sessions(status);
CREATE INDEX IF NOT EXISTS idx_participants_session     ON session_participants(session_id);
CREATE INDEX IF NOT EXISTS idx_participants_user        ON session_participants(user_id);
CREATE INDEX IF NOT EXISTS idx_outbox_status            ON outbox_transactions(status);
CREATE INDEX IF NOT EXISTS idx_outbox_aggregate         ON outbox_transactions(aggregate_id);
CREATE INDEX IF NOT EXISTS idx_outbox_user              ON outbox_transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_outbox_created_at        ON outbox_transactions(created_at);
