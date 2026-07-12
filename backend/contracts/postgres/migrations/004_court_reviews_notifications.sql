CREATE TABLE IF NOT EXISTS court_reviews (
    id TEXT PRIMARY KEY,
    court_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    booking_id TEXT NOT NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, booking_id)
);

CREATE INDEX IF NOT EXISTS idx_court_reviews_court_id ON court_reviews (court_id);
CREATE INDEX IF NOT EXISTS idx_court_reviews_user_id ON court_reviews (user_id);

CREATE TABLE IF NOT EXISTS notifications (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    data JSONB DEFAULT '{}',
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications (user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications (user_id, read);

ALTER TABLE users ADD COLUMN IF NOT EXISTS fcm_token TEXT;
