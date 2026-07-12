# Data Model: Court Manager & Booking System

## Schema Changes

### Venue (extended)

Add to existing `venues` table:

| Column | Type | Notes |
|--------|------|-------|
| `description` | text | Nullable. Rich text description of the venue |
| `images` | jsonb | Array of `{url, alt, sort_order}` objects |
| `website` | text | Nullable. Venue website URL |

Existing columns unchanged: `id`, `owner_user_id`, `name`, `address`,
`location`, `contact_phone`, `status`.

### Court (extended)

Add to existing `courts` table:

| Column | Type | Notes |
|--------|------|-------|
| `description` | text | Nullable. Rich text description |
| `images` | jsonb | `[{url, alt, sort_order}]` — hero + gallery |
| `price_per_hour` | decimal(8,2) | Price in local currency per hour |
| `phone` | text | Nullable. Direct court/venue phone |
| `opening_hours` | jsonb | Weekly schedule (see schema below) |
| `booking_slot_minutes` | int | Slot granularity, default 60 |

Existing columns unchanged: `id`, `venue_id`, `name`, `sport_type`,
`surface_type`, `skill_level`, `status`, `location`.

**`opening_hours` JSONB schema:**

```json
{
  "mon": {"open": "08:00", "close": "22:00", "closed": false},
  "tue": {"open": "08:00", "close": "22:00", "closed": false},
  "wed": {"open": "08:00", "close": "22:00", "closed": false},
  "thu": {"open": "08:00", "close": "22:00", "closed": false},
  "fri": {"open": "08:00", "close": "22:00", "closed": false},
  "sat": {"open": "09:00", "close": "20:00", "closed": false},
  "sun": {"closed": true}
}
```

## New Entities

### VenueManager

Junction table linking users to venues with management roles.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | uuid | PK |
| `user_id` | uuid | FK → users, NOT NULL |
| `venue_id` | uuid | FK → venues, NOT NULL |
| `role` | text | NOT NULL, default 'manager' |
| `granted_at` | timestamptz | NOT NULL, default now() |

**Constraints:**
- `UNIQUE(venue_id, user_id)` — one role per user per venue
- `role` CHECK IN ('owner', 'manager')

**Relationships:**
- Belongs to one user and one venue
- A user can have multiple venue_manager records (multiple venues)
- A venue can have multiple managers

### CourtBlock

Represents blocked time slots (maintenance, events, private use).

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | uuid | PK |
| `court_id` | uuid | FK → courts, NOT NULL |
| `start_time` | timestamptz | NOT NULL |
| `end_time` | timestamptz | NOT NULL |
| `reason` | text | NOT NULL ('maintenance', 'event', 'private', 'other') |
| `note` | text | Nullable |
| `created_by` | uuid | FK → users, NOT NULL |
| `created_at` | timestamptz | NOT NULL, default now() |

**Constraints:**
- `CHECK (end_time > start_time)`
- Exclude gist constraint on `(court_id, tsrange(start_time, end_time))`

**Relationships:**
- Belongs to one court
- Created by one user (manager)

### CourtPost

Manager-created posts that appear on court profile pages.

| Column | Type | Constraints |
|--------|------|-------------|
| `id` | uuid | PK |
| `court_id` | uuid | FK → courts, NOT NULL |
| `author_user_id` | uuid | FK → users, NOT NULL |
| `title` | text | NOT NULL |
| `body` | text | NOT NULL |
| `image_url` | text | Nullable |
| `published_at` | timestamptz | NOT NULL, default now() |
| `created_at` | timestamptz | NOT NULL, default now() |

**Constraints:**
- `court_id` indexed
- `published_at` indexed (for reverse-chron ordering)

**Relationships:**
- Belongs to one court
- Written by one user (manager)

## Existing Entity Changes

### Booking (no schema change)

The existing `bookings` table already has all needed columns:
`id`, `court_id`, `user_id`, `start_time`, `end_time`,
`booking_window` (generated tsrange), `status`, `created_at`.

The `EXCLUDE USING gist` constraint already prevents double-booking
for confirmed bookings.

**New event type**: `CourtBookingRequested` (in addition to existing
`VenueBookRequested`). Same outbox + Kafka pattern.

### UserRole (enum extension)

Add `court_manager` to the existing `UserRole` enum:

```python
class UserRole(str, Enum):
    admin = "admin"
    standard_user = "standard_user"
    coach = "coach"
    venue_owner = "venue_owner"
    court_manager = "court_manager"  # NEW
```

## Indexes

| Table | Index | Purpose |
|-------|-------|---------|
| `venue_managers` | `venue_managers(venue_id)` | Lookup managers by venue |
| `venue_managers` | `venue_managers(user_id)` | Lookup venues by manager |
| `court_blocks` | `court_blocks(court_id, start_time, end_time)` | Availability queries |
| `court_posts` | `court_posts(court_id, published_at)` | Court profile posts |
| `courts` | `courts(venue_id)` | Already exists |
| `courts` | `courts(sport_type)` | Sport-based filtering |
| `courts` | `courts(price_per_hour)` | Price-range filtering |

## Derived Availability Model

The availability grid for a court on a given date is computed by:

1. Fetch the court's `opening_hours` for that day of week
2. If `closed: true`, return empty grid
3. Generate time slots from `open` to `close` at `booking_slot_minutes`
   granularity
4. Query confirmed bookings for that court+date → mark slots as `booked`
5. Query court blocks for that court+date → mark slots as `blocked`
6. Remaining slots are `available`

This is computed on-demand per request, not materialized.

## State Rules

- A court can only be booked when `status = 'open'`
- Blocked slots cannot overlap confirmed bookings (enforced at write time)
- Changing a court's `opening_hours` does not affect existing bookings
  (grandfathered)
- Setting a court to `maintenance` or `closed` hides it from discovery
  but does not cancel existing bookings
- Court posts are append-only (no edit/delete in MVP)
