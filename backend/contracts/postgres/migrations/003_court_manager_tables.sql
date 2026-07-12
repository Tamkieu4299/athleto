-- Migration 003: Court Manager & Booking System
-- Extends venues/courts with new columns, adds venue_managers,
-- court_blocks, and court_posts tables.

-- Extend venues table
ALTER TABLE venues ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE venues ADD COLUMN IF NOT EXISTS images JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE venues ADD COLUMN IF NOT EXISTS website TEXT;

-- Extend courts table
ALTER TABLE courts ADD COLUMN IF NOT EXISTS description TEXT;
ALTER TABLE courts ADD COLUMN IF NOT EXISTS images JSONB NOT NULL DEFAULT '[]'::jsonb;
ALTER TABLE courts ADD COLUMN IF NOT EXISTS price_per_hour NUMERIC(8,2);
ALTER TABLE courts ADD COLUMN IF NOT EXISTS phone TEXT;
ALTER TABLE courts ADD COLUMN IF NOT EXISTS opening_hours JSONB NOT NULL DEFAULT '{}'::jsonb;
ALTER TABLE courts ADD COLUMN IF NOT EXISTS booking_slot_minutes INT NOT NULL DEFAULT 60;

-- Venue managers junction table
CREATE TABLE IF NOT EXISTS venue_managers (
    id          TEXT PRIMARY KEY,
    user_id     TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    venue_id    TEXT NOT NULL REFERENCES venues(id) ON DELETE CASCADE,
    role        TEXT NOT NULL DEFAULT 'manager',
    granted_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (venue_id, user_id)
);

-- Court blocks (maintenance, events, private)
CREATE TABLE IF NOT EXISTS court_blocks (
    id          TEXT PRIMARY KEY,
    court_id    TEXT NOT NULL REFERENCES courts(id) ON DELETE CASCADE,
    start_time  TIMESTAMPTZ NOT NULL,
    end_time    TIMESTAMPTZ NOT NULL,
    reason      TEXT NOT NULL,
    note        TEXT,
    created_by  TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT block_time_check CHECK (end_time > start_time)
);

-- Court posts (manager updates)
CREATE TABLE IF NOT EXISTS court_posts (
    id              TEXT PRIMARY KEY,
    court_id        TEXT NOT NULL REFERENCES courts(id) ON DELETE CASCADE,
    author_user_id  TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title           TEXT NOT NULL,
    body            TEXT NOT NULL,
    image_url       TEXT,
    published_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_venue_managers_user    ON venue_managers(user_id);
CREATE INDEX IF NOT EXISTS idx_venue_managers_venue   ON venue_managers(venue_id);
CREATE INDEX IF NOT EXISTS idx_court_blocks_court     ON court_blocks(court_id, start_time, end_time);
CREATE INDEX IF NOT EXISTS idx_court_posts_court      ON court_posts(court_id, published_at);
CREATE INDEX IF NOT EXISTS idx_courts_sport_type      ON courts(sport_type);
CREATE INDEX IF NOT EXISTS idx_courts_price           ON courts(price_per_hour);
