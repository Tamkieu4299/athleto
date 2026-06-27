# Data Model: Sports Social Ecosystem

## Core Entities

### User

- `id`
- `email`
- `phone_number`
- `password_hash`
- `role`
- `status`
- `created_at`

Relationships:
- One user owns one primary profile.
- One user may host many sessions, venues, bookings, and reviews.

### Profile

- `id`
- `user_id`
- `display_name`
- `bio`
- `avatar_url`
- `location`
- `sports`
- `missions`
- `achievements`
- `media_items`
- `created_at`

Relationships:
- Belongs to one user.
- Receives appended reviews, mission results, and media metadata.

### Session

- `id`
- `host_user_id`
- `workspace_type`
- `context_id`
- `title`
- `sport_type`
- `skill_level`
- `location`
- `starts_at`
- `ends_at`
- `capacity`
- `approval_mode`
- `status`

Relationships:
- Belongs to one host user.
- Has many attendees, chats, and reviews.
- Can represent a club event, match, or class.

### SessionParticipant

- `id`
- `session_id`
- `user_id`
- `participant_role`
- `join_status`
- `joined_at`

Relationships:
- Joins one session and one user.
- Tracks approval and attendance state.

### Workspace

- `id`
- `owner_user_id`
- `workspace_type`
- `name`
- `description`
- `status`
- `created_at`

Relationships:
- Owned by one coach or trainer.
- Reuses profile and session primitives.

### Venue

- `id`
- `owner_user_id`
- `name`
- `address`
- `location`
- `contact_phone`
- `status`

Relationships:
- Belongs to one venue owner.
- Has many courts.

### Court

- `id`
- `venue_id`
- `name`
- `sport_type`
- `surface_type`
- `skill_level`
- `status`

Relationships:
- Belongs to one venue.
- Has many bookings and search index records.

### Booking

- `id`
- `court_id`
- `user_id`
- `start_time`
- `end_time`
- `status`
- `created_at`

Relationships:
- Belongs to one court and one user.
- Must not overlap another confirmed booking for the same court.

### ChatThread

- `id`
- `session_id`
- `topic`
- `created_at`

Relationships:
- Belongs to one session.
- Contains many messages.

### ChatMessage

- `id`
- `thread_id`
- `user_id`
- `message_text`
- `media_url`
- `sent_at`

Relationships:
- Belongs to one chat thread and one sender.

### Review

- `id`
- `session_id`
- `reviewer_user_id`
- `reviewed_user_id`
- `rating`
- `comment`
- `created_at`

Relationships:
- Belongs to one session and two users.
- Appended to profile history after the event.

## MongoDB Document Groups

### user_profiles

- Flexible identity, mission, achievement, and media history.
- Stores arrays for daily missions, sports achievements, and media links.

### social_feeds

- Time-ordered posts for profile updates, mission results, session posts, and
  media sharing.

### chats

- Session-linked conversation history and message metadata.

## Derived Search Model

### sessions_and_courts

- Derived from PostgreSQL session and court records.
- Contains searchable location, sport, and skill fields.
- Supports geospatial proximity queries and discovery ranking.

## State Rules

- Booking and session availability must be validated from PostgreSQL first.
- Elasticsearch is updated only after authoritative writes succeed.
- Profile history grows by append-only updates for mission, review, and media
  events.
- Workspace records reuse the same social identity primitives as sessions.

