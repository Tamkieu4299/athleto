# Data Model: Venue/Court Images, Reviews & Ratings, Push Notifications

**Branch**: `008-venue-court-images-reviews-notifications` | **Date**: 2026-07-12

## Schema Changes

### Migration: `004_court_reviews_notifications.sql`

```sql
-- Court reviews: one review per user per court per booking
CREATE TABLE IF NOT EXISTS court_reviews (
    id TEXT PRIMARY KEY,
    court_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    booking_id TEXT NOT NULL,
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, booking_id)  -- one review per booking
);

CREATE INDEX IF NOT EXISTS idx_court_reviews_court_id ON court_reviews (court_id);
CREATE INDEX IF NOT EXISTS idx_court_reviews_user_id ON court_reviews (user_id);

-- Notifications: in-app + push notification records
CREATE TABLE IF NOT EXISTS notifications (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    type TEXT NOT NULL,           -- booking_confirmed, booking_cancelled, new_booking, review_received
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    data JSONB DEFAULT '{}',      -- arbitrary payload (booking_id, court_id, etc.)
    read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications (user_id);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications (user_id, read);

-- FCM device tokens: one per user (latest wins)
ALTER TABLE users ADD COLUMN IF NOT EXISTS fcm_token TEXT;
```

## Updated Entities

### Venue (extended — `images` field already exists)

```json
{
  "images": [
    {
      "url": "https://s3.amazonaws.com/bucket/venues/venue_1/img_001.jpg",
      "alt": "Main entrance",
      "sort_order": 0,
      "asset_id": "asset_abc123"
    }
  ]
}
```

### Court (extended — `images` field already exists)

Same structure as Venue images.

### CourtReview (new)

```json
{
  "id": "court_review_1",
  "court_id": "court_5",
  "user_id": "user_3",
  "booking_id": "booking_12",
  "rating": 5,
  "comment": "Great court, well-maintained surface.",
  "created_at": "2026-07-12T14:30:00Z"
}
```

### Notification (new)

```json
{
  "id": "notif_1",
  "user_id": "user_3",
  "type": "booking_confirmed",
  "title": "Booking Confirmed",
  "body": "Your booking at Tennis Club Central on Jul 15 at 10:00 is confirmed.",
  "data": {
    "booking_id": "booking_12",
    "court_id": "court_5",
    "court_name": "Court 1 - Clay",
    "start_time": "2026-07-15T10:00:00Z"
  },
  "read": false,
  "created_at": "2026-07-12T14:30:00Z"
}
```

### User (extended)

```json
{
  "fcm_token": "device_token_string_here"
}
```

## In-Memory Store Additions

```python
# store.py additions
court_reviews: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
notifications: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
```

## Relationships

```
User (1) ──has many──> CourtReview
User (1) ──has many──> Notification
Court (1) ──has many──> CourtReview
Booking (1) ──has one──> CourtReview  (unique per booking)
Court (1) ──has many──> Image[]       (JSONB array)
Venue (1) ──has many──> Image[]       (JSONB array)
```
