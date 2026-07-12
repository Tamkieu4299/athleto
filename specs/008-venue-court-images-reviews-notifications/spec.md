# Feature Specification: Venue/Court Images, Player Reviews & Ratings, Push Notifications

**Feature Branch**: `008-venue-court-images-reviews-notifications`

**Created**: 2026-07-12

**Status**: Draft

**Input**: User description: "Implement venue/court image upload with presigned URLs, player reviews and ratings per court with average rating aggregation, and push notifications for booking confirmation/cancellation/status changes."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Court Manager uploads images to venues and courts (Priority: P1)

As a court manager, I need to upload images (hero + gallery) to my venues
and courts so that players can see what my facilities look like before
booking.

**Why this priority**: Images are the first visual impression for players.
Without them, the court profile is incomplete and discovery is less
effective.

**Independent Test**: A court manager can upload images via the venue/court
editor, images are stored via presigned URL, and they appear on the
player-facing court profile gallery.

**Acceptance Scenarios**:

1. **Given** a court manager editing a venue or court, **When** they tap
   "Add Photos", **Then** they can pick images from their device gallery
   or camera.
2. **Given** the court manager selects images, **When** the upload
   completes, **Then** the images are stored on the object storage
   backend and attached to the venue/court entity.
3. **Given** a court manager has uploaded images, **When** a player views
   the court profile, **Then** they see a scrollable image gallery with
   the uploaded photos.
4. **Given** a court manager has uploaded images, **When** they remove an
   image, **Then** it is removed from the gallery and the storage backend.
5. **Given** a court manager is offline or the upload fails, **When** the
   connection is restored, **Then** the upload retries automatically.

---

### User Story 2 — Player reviews and rates a court (Priority: P1)

As a player, I need to rate and review courts I've booked so that other
players can make informed decisions and managers get feedback.

**Why this priority**: Reviews build trust and drive booking decisions.
Tied directly to the booking flow — players review after playing.

**Independent Test**: A player who has a completed (confirmed) booking at a
court can leave a 1-5 star rating and optional written review. The court's
average rating updates immediately.

**Acceptance Scenarios**:

1. **Given** a player with a completed booking at a court, **When** they
   open the court profile, **Then** they see a "Write a Review" prompt.
2. **Given** a player tapping "Write a Review", **When** they select a
   star rating (1-5) and optionally write a comment, **Then** the review
   is submitted and saved.
3. **Given** a player has already reviewed a court, **When** they try to
   review again, **Then** they are told they can only review once per
   booking.
4. **Given** a court with multiple reviews, **When** a player views the
   court profile, **Then** they see the average rating and total review
   count.
5. **Given** a court with reviews, **When** a player taps "Reviews", **Then**
   they see a list of all reviews sorted by most recent, with star rating,
   reviewer name, comment, and date.

---

### User Story 3 — Push notifications for booking events (Priority: P2)

As a player or court manager, I need to receive push notifications when
booking status changes (confirmed, cancelled) so that I'm always informed
without having to check the app.

**Why this priority**: Notifications close the booking loop — players need
to know their booking is confirmed, managers need to know when a booking
is created or cancelled.

**Independent Test**: After a booking is confirmed or cancelled via the
worker, the affected user receives a push notification on their device.

**Acceptance Scenarios**:

1. **Given** a player with a confirmed booking, **When** the booking
   status changes to confirmed, **Then** they receive a push notification
   saying "Your booking at [court] on [date] is confirmed."
2. **Given** a court manager, **When** a player books a slot at their
   court, **Then** they receive a push notification saying "New booking
   at [court] on [date] at [time]."
3. **Given** a player with a confirmed booking, **When** the booking is
   cancelled, **Then** they receive a push notification saying "Your
   booking at [court] on [date] has been cancelled."
4. **Given** a user who has not granted notification permissions, **When**
   they open the app, **Then** they are prompted to enable notifications.
5. **Given** a user without a stored FCM token, **When** they log in or
   register, **Then** their device token is registered with the backend.

---

### Edge Cases

- What happens when a player tries to upload an image that's too large?
  (Reject with clear error, max 10MB per image)
- What happens when a court has 50+ images? (Paginate gallery, lazy load)
- What happens when a player tries to review a court they haven't booked?
  (Deny — require completed booking)
- What happens when a user's device has notifications disabled at OS level?
  (Backend still sends, OS silently drops — no error)
- What happens when the FCM token expires or device changes? (Re-register
  on each app launch)
- What happens when presigned URL expires before upload completes? (Return
  fresh URL, retry on client)

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST generate presigned URLs for image uploads to S3/GCS
  object storage.
- **FR-002**: System MUST allow court managers to upload multiple images
  (hero + gallery) to venues and courts.
- **FR-003**: System MUST store image metadata (URL, alt text, sort order)
  as JSONB on Venue/Court `images` field.
- **FR-004**: System MUST render image galleries on the player-facing court
  profile page with lazy loading.
- **FR-005**: System MUST allow players to leave one review per completed
  booking per court (1-5 star rating + optional comment).
- **FR-006**: System MUST compute and cache the average rating and review
  count per court.
- **FR-007**: System MUST display reviews on the court profile page sorted
  by most recent.
- **FR-008**: System MUST send push notifications via Firebase Cloud
  Messaging (FCM) when booking status changes.
- **FR-009**: System MUST store FCM device tokens per user and re-register
  on each app launch.
- **FR-010**: System MUST support notification types: booking_confirmed,
  booking_cancelled, new_booking (for managers).

### Key Entities *(include if feature involves data)*

- **Venue.images** (existing field): `[{url, alt, sort_order, asset_id}]`
- **Court.images** (existing field): `[{url, alt, sort_order, asset_id}]`
- **CourtReview** (new): court_id, user_id, booking_id, rating (1-5),
  comment, created_at. One review per booking per user.
- **User.fcm_token** (new): stored per device, updated on each login.
- **Notification** (new): id, user_id, type, title, body, data, read, created_at.

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: Court managers can upload 5+ images in under 30 seconds.
- **SC-002**: Court profile gallery loads in under 500ms with 20+ images.
- **SC-003**: Players can leave a review in under 15 seconds from court
  profile.
- **SC-004**: Average rating updates within 1 second of review submission.
- **SC-005**: Push notifications arrive within 5 seconds of booking status
  change.

---

## Assumptions

- Object storage (S3 or GCS) is available or will be configured. If not,
  images fall back to local file serving for development.
- Firebase project exists and FCM credentials are available for the
  backend.
- The existing booking worker flow handles the notification dispatch as
  a downstream event.
- Image processing (resize, compress) is handled client-side or deferred
  to a future enhancement.
- The `CourtReview` entity extends the existing session-based `Review`
  model to support court-level reviews.
