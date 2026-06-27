# API Contract: Sports Social Ecosystem

## Authentication

- All protected endpoints require JWT authentication.
- Role checks happen on the backend.

## Profile Endpoints

### `POST /api/v1/auth/register`

Creates a user account and primary profile.

### `POST /api/v1/auth/login`

Returns an access token for authenticated requests.

### `GET /api/v1/profile/me`

Returns the current user's profile, media history, missions, and achievements.

### `PATCH /api/v1/profile/me`

Updates basic profile fields and profile metadata.

## Session Endpoints

### `POST /api/v1/sessions`

Creates a club, match, or class session.

Request includes:
- `workspace_type`
- `title`
- `sport_type`
- `skill_level`
- `location`
- `starts_at`
- `ends_at`
- `capacity`
- `approval_mode`

### `POST /api/v1/sessions/{id}/join`

Creates a join request or immediately accepts the attendee based on approval
mode and capacity.

### `GET /api/v1/sessions/{id}`

Returns session details, participants, chat metadata, and status.

## Discovery Endpoints

### `GET /api/v1/search`

Query parameters:
- `lat`
- `lon`
- `radius_km`
- `sport`
- `level`

Returns nearby sessions and courts ordered by relevance.

## Booking Endpoints

### `POST /api/v1/venues`

Registers a venue.

### `POST /api/v1/venues/{id}/courts`

Registers courts for a venue.

### `POST /api/v1/bookings`

Creates a court booking when availability exists.

## Chat and Review Endpoints

### `GET /api/v1/sessions/{id}/chat`

Returns the session chat thread and recent messages.

### `POST /api/v1/reviews`

Creates a review for a session participant or host and appends it to profile
history.

## Workspace Endpoints

### `POST /api/v1/workspaces`

Creates a coach or trainer workspace that reuses the shared profile/session
model.

### `POST /api/v1/workspaces/{id}/classes`

Creates a class post inside a workspace.

