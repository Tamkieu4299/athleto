# API Contract: Court Manager & Booking System

## Authentication & Authorization

- All protected endpoints require JWT authentication.
- Role-based access: `court_manager` and `admin` can manage venues/courts.
- Players (`standard_user`) can discover and book.
- Role is checked via `require_role()` dependency.

---

## Venue Management Endpoints

### `POST /api/v1/venues`

**Auth**: `court_manager`, `admin`

Creates a venue.

**Request:**
```json
{
  "name": "Metropolitan Tennis Club",
  "address": "123 Sport Ave, Brooklyn, NY",
  "location": {"lat": 40.6782, "lon": -73.9442},
  "contact_phone": "+1-555-0100",
  "description": "Premier tennis facility with 6 courts",
  "website": "https://metrotennis.com"
}
```

**Response**: `201 Created` — VenueResponse

### `GET /api/v1/venues`

**Auth**: Any authenticated user

Returns all venues.

### `GET /api/v1/venues/{venue_id}`

**Auth**: Any authenticated user

Returns venue details with court count and manager info.

### `PUT /api/v1/venues/{venue_id}`

**Auth**: `court_manager` (must be manager of this venue), `admin`

Updates venue fields.

---

## Court Management Endpoints

### `POST /api/v1/venues/{venue_id}/courts`

**Auth**: `court_manager` (must be manager of this venue), `admin`

Creates a court under a venue.

**Request:**
```json
{
  "name": "Court A — Center Court",
  "sport_type": "Tennis",
  "surface_type": "Hard",
  "skill_level": "All levels",
  "description": "Championship hard court with lighting",
  "price_per_hour": 25.00,
  "phone": "+1-555-0101",
  "booking_slot_minutes": 60,
  "opening_hours": {
    "mon": {"open": "08:00", "close": "22:00"},
    "tue": {"open": "08:00", "close": "22:00"},
    "wed": {"open": "08:00", "close": "22:00"},
    "thu": {"open": "08:00", "close": "22:00"},
    "fri": {"open": "08:00", "close": "22:00"},
    "sat": {"open": "09:00", "close": "20:00"},
    "sun": null
  }
}
```

**Response**: `201 Created` — CourtResponse

### `GET /api/v1/venues/{venue_id}/courts`

**Auth**: Any authenticated user

Returns all courts for a venue.

### `GET /api/v1/courts/{court_id}`

**Auth**: Any authenticated user

Returns full court details including images, hours, pricing, and
manager info.

### `PUT /api/v1/courts/{court_id}`

**Auth**: `court_manager` (must be manager of parent venue), `admin`

Updates court fields.

### `DELETE /api/v1/courts/{court_id}`

**Auth**: `court_manager` (must be manager of parent venue), `admin`

Soft-deletes a court (sets `status = 'deleted'`).

---

## Court Image Endpoints

### `POST /api/v1/courts/{court_id}/images/presign`

**Auth**: `court_manager` (must be manager), `admin`

Returns presigned upload URL for a court image.

**Response:**
```json
{
  "asset_id": "uuid",
  "upload_url": "https://storage...",
  "asset_url": "https://storage..."
}
```

### `POST /api/v1/courts/{court_id}/images`

**Auth**: `court_manager` (must be manager), `admin`

Registers an uploaded image to the court.

**Request:**
```json
{
  "asset_id": "uuid",
  "url": "https://storage...",
  "alt": "Center Court — indoor view",
  "sort_order": 0
}
```

---

## Court Availability Endpoint

### `GET /api/v1/courts/{court_id}/availability?date=2026-07-15`

**Auth**: Any authenticated user

Returns the availability grid for a court on a given date.

**Response:**
```json
{
  "court_id": "court_123",
  "date": "2026-07-15",
  "slot_minutes": 60,
  "slots": [
    {"start": "08:00", "end": "09:00", "status": "available"},
    {"start": "09:00", "end": "10:00", "status": "booked", "booking_id": "bk_456"},
    {"start": "10:00", "end": "11:00", "status": "available"},
    {"start": "11:00", "end": "12:00", "status": "blocked", "reason": "maintenance"},
    ...
  ]
}
```

---

## Court Block Endpoints

### `POST /api/v1/courts/{court_id}/blocks`

**Auth**: `court_manager` (must be manager), `admin`

Blocks a time slot on a court.

**Request:**
```json
{
  "start_time": "2026-07-15T14:00:00Z",
  "end_time": "2026-07-15T18:00:00Z",
  "reason": "maintenance",
  "note": "Resurfacing work"
}
```

**Response**: `201 Created` — CourtBlockResponse

### `DELETE /api/v1/courts/{court_id}/blocks/{block_id}`

**Auth**: `court_manager` (must be manager), `admin`

Removes a block (only if no confirmed bookings overlap).

---

## Booking Endpoints (extended)

### `POST /api/v1/courts/{court_id}/bookings`

**Auth**: Any authenticated user

Creates a booking for a specific time slot. Uses the existing
outbox + Kafka pattern.

**Request:**
```json
{
  "start_time": "2026-07-15T10:00:00Z",
  "end_time": "2026-07-15T11:00:00Z"
}
```

**Response**: `202 Accepted`
```json
{
  "tracking_id": "txn_abc123",
  "status": "pending",
  "polling_url": "/api/v1/transactions/txn_abc123"
}
```

### `GET /api/v1/courts/{court_id}/bookings`

**Auth**: `court_manager` (must be manager), `admin`

Returns all bookings for a court (manager view).

### `PUT /api/v1/bookings/{booking_id}/status`

**Auth**: `court_manager` (must be manager of parent venue), `admin`

Updates booking status (confirm/cancel).

**Request:**
```json
{
  "status": "confirmed"
}
```

---

## Court Post Endpoints

### `POST /api/v1/courts/{court_id}/posts`

**Auth**: `court_manager` (must be manager), `admin`

Creates a post on a court profile.

**Request:**
```json
{
  "title": "Court Resurfacing Complete",
  "body": "We've completed the resurfacing work. Courts are back in action!",
  "image_url": "https://storage..."
}
```

**Response**: `201 Created` — CourtPostResponse

### `GET /api/v1/courts/{court_id}/posts`

**Auth**: Any authenticated user

Returns posts for a court in reverse-chronological order.

---

## Discovery Endpoint (extended)

### `GET /api/v1/search/courts`

**Auth**: Any authenticated user

Search courts with filters.

**Query Parameters:**
- `q` — text search (name, description)
- `sport` — sport type filter
- `surface` — surface type filter
- `skill_level` — skill level filter
- `lat`, `lon` — user location for proximity
- `radius_km` — search radius (default 10)
- `min_price`, `max_price` — price range
- `open_now` — boolean, filter to currently open courts
- `sort` — `distance`, `price_asc`, `price_desc`, `rating`

**Response:**
```json
{
  "results": [
    {
      "court_id": "court_123",
      "venue_name": "Metropolitan Tennis Club",
      "court_name": "Court A",
      "sport_type": "Tennis",
      "surface_type": "Hard",
      "price_per_hour": 25.00,
      "distance_km": 1.2,
      "rating": 4.5,
      "images": [{"url": "...", "alt": "..."}],
      "location": {"lat": 40.6782, "lon": -73.9442}
    }
  ],
  "total": 42
}
```

---

## Manager Endpoints

### `GET /api/v1/manager/venues`

**Auth**: `court_manager`, `admin`

Returns venues managed by the current user.

### `GET /api/v1/manager/stats`

**Auth**: `court_manager`, `admin`

Returns aggregated stats: total courts, occupancy rate, upcoming
bookings, pending confirmations.

**Response:**
```json
{
  "total_venues": 2,
  "total_courts": 8,
  "occupancy_rate": 0.72,
  "upcoming_bookings": 24,
  "pending_confirmations": 3
}
```

---

## Navigation Contract

The bottom navigation bar is role-conditional:

| Role | Tabs |
|------|------|
| `standard_user` | Home, Explore, Chat, Host (FAB), Bookings, Profile |
| `court_manager` | Home, **My Courts**, Chat, Host (FAB), Bookings, Profile |
| `coach` | Home, Explore, Chat, Host (FAB), Bookings, Profile |
| `admin` | Home, **Dashboard**, Chat, Host (FAB), Bookings, Profile |

The Explore tab (players) links to the court discovery page with
filters. The My Courts tab (managers) links to the venue/court
management dashboard.
