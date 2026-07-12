# API Contracts: Venue/Court Images, Reviews & Ratings, Push Notifications

**Branch**: `008-venue-court-images-reviews-notifications` | **Date**: 2026-07-12

## Image Upload

### `POST /api/v1/media/presign` (existing, extend)

Generate a presigned URL for direct upload to object storage.

**Request**:
```json
{
  "filename": "court_photo.jpg",
  "content_type": "image/jpeg"
}
```

**Response**:
```json
{
  "asset_id": "asset_abc123",
  "upload_url": "https://s3.amazonaws.com/bucket?...",
  "asset_url": "https://s3.amazonaws.com/bucket/court_photo.jpg",
  "content_type": "image/jpeg"
}
```

**Error**: `501 Not Implemented` if object storage not configured.

---

### `POST /api/v1/media/upload` (new — dev fallback)

Upload image directly to local filesystem (for development without S3).

**Request**: `multipart/form-data` with `file` field.

**Response**:
```json
{
  "asset_id": "asset_abc123",
  "url": "/uploads/media/asset_abc123.jpg",
  "filename": "court_photo.jpg",
  "content_type": "image/jpeg"
}
```

**Auth**: Required (`court_manager` or `admin`).

---

### `POST /api/v1/venues/{venue_id}/images` (new)

Register an uploaded image on a venue.

**Request**:
```json
{
  "asset_id": "asset_abc123",
  "url": "https://s3.amazonaws.com/bucket/venue_img.jpg",
  "alt": "Main entrance",
  "sort_order": 0
}
```

**Response**: `VenueResponse` with updated images list.

**Auth**: Required (`court_manager` managing this venue, or `admin`).

---

### `DELETE /api/v1/venues/{venue_id}/images/{asset_id}` (new)

Remove an image from a venue.

**Response**: `VenueResponse` with updated images list.

**Auth**: Required (`court_manager` managing this venue, or `admin`).

---

### `POST /api/v1/courts/{court_id}/images` (new)

Register an uploaded image on a court.

**Request**:
```json
{
  "asset_id": "asset_abc123",
  "url": "https://s3.amazonaws.com/bucket/court_img.jpg",
  "alt": "Clay surface view",
  "sort_order": 1
}
```

**Response**: `CourtResponse` with updated images list.

**Auth**: Required (`court_manager` managing this court, or `admin`).

---

### `DELETE /api/v1/courts/{court_id}/images/{asset_id}` (new)

Remove an image from a court.

**Response**: `CourtResponse` with updated images list.

**Auth**: Required (`court_manager` managing this court, or `admin`).

---

## Court Reviews & Ratings

### `POST /api/v1/courts/{court_id}/reviews` (new)

Create a review for a court. Requires a completed (confirmed) booking by
the reviewer at this court.

**Request**:
```json
{
  "booking_id": "booking_12",
  "rating": 5,
  "comment": "Great court, well-maintained surface."
}
```

**Response**:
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

**Errors**:
- `400` — No completed booking at this court for this user.
- `409` — Already reviewed this booking.

**Auth**: Required.

---

### `GET /api/v1/courts/{court_id}/reviews` (new)

List reviews for a court with aggregated rating.

**Response**:
```json
{
  "avg_rating": 4.3,
  "review_count": 12,
  "reviews": [
    {
      "id": "court_review_1",
      "court_id": "court_5",
      "user_id": "user_3",
      "booking_id": "booking_12",
      "rating": 5,
      "comment": "Great court, well-maintained surface.",
      "created_at": "2026-07-12T14:30:00Z"
    }
  ]
}
```

**Auth**: None (public).

---

### `GET /api/v1/users/me/reviews` (new)

List reviews written by the current user.

**Response**:
```json
[
  {
    "id": "court_review_1",
    "court_id": "court_5",
    "court_name": "Court 1 - Clay",
    "booking_id": "booking_12",
    "rating": 5,
    "comment": "Great court, well-maintained surface.",
    "created_at": "2026-07-12T14:30:00Z"
  }
]
```

**Auth**: Required.

---

## Push Notifications

### `POST /api/v1/notifications/register` (new)

Register or update the FCM device token for the current user.

**Request**:
```json
{
  "fcm_token": "device_token_string_here",
  "platform": "ios"
}
```

**Response**: `{"ok": true}`

**Auth**: Required.

---

### `GET /api/v1/notifications` (new)

List notifications for the current user.

**Query params**: `?unread_only=true` (optional, default false), `?limit=20` (optional)

**Response**:
```json
{
  "notifications": [
    {
      "id": "notif_1",
      "type": "booking_confirmed",
      "title": "Booking Confirmed",
      "body": "Your booking at Tennis Club Central on Jul 15 at 10:00 is confirmed.",
      "data": {
        "booking_id": "booking_12",
        "court_id": "court_5"
      },
      "read": false,
      "created_at": "2026-07-12T14:30:00Z"
    }
  ],
  "unread_count": 3
}
```

**Auth**: Required.

---

### `PUT /api/v1/notifications/{notification_id}/read` (new)

Mark a notification as read.

**Response**: `{"ok": true}`

**Auth**: Required.

---

### `PUT /api/v1/notifications/read-all` (new)

Mark all notifications as read for the current user.

**Response**: `{"ok": true, "marked": 5}`

**Auth**: Required.

---

## Worker Events (internal)

### On `VenueBookingConfirmedEvent`

The venue booking worker, after confirming a booking, should:

1. Create a `Notification` record for the player (type: `booking_confirmed`).
2. Create a `Notification` record for the court manager (type: `new_booking`).
3. Dispatch FCM push to both users' `fcm_token` if available.

### On `BookingCancelledEvent`

1. Create a `Notification` record for the player (type: `booking_cancelled`).
2. Dispatch FCM push to the player.
