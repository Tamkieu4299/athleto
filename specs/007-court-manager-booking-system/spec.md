# Feature Specification: Court Manager & Booking System

**Feature Branch**: `007-court-manager-booking-system`

**Created**: 2026-07-12

**Status**: Draft

**Input**: User description: "Build a court management and booking system where court managers can create and manage courts with images, schedules, and pricing, and players can discover courts by sport/address/price and book time slots."

---

## User Scenarios & Testing *(mandatory)*

### User Story 1 — Court Manager creates and manages venue + courts (Priority: P1)

As a court manager, I need to create my venue profile and register courts with
details (images, address, sport type, surface, pricing, operating hours) so
that players can discover and book my courts.

**Why this priority**: Without court inventory, there is nothing to discover
or book. This is the foundational data entry point.

**Independent Test**: A court manager can create a venue, add multiple courts
with full details, upload images, set operating hours and pricing, and see
them appear in the player discovery feed.

**Acceptance Scenarios**:

1. **Given** a user with the `court_manager` role, **When** they create a
   venue with name, address, and contact info, **Then** the venue is saved
   and appears in their managed venues list.
2. **Given** a managed venue, **When** the manager adds a court with sport
   type, surface, skill level, pricing, and operating hours, **Then** the
   court is saved and becomes discoverable by players.
3. **Given** a managed court, **When** the manager uploads images (hero +
   gallery), **Then** the images are stored and displayed on the court
   profile page.
4. **Given** a managed court, **When** the manager updates details (name,
   pricing, hours, status), **Then** the changes are reflected immediately
   in player-facing views.
5. **Given** a managed court, **When** the manager sets it to
   `maintenance` or `closed` status, **Then** the court is hidden from
   player discovery and booking.

---

### User Story 2 — Player discovers courts by filters (Priority: P1)

As a player, I need to search and filter courts by sport type, location,
price, surface, and availability so that I can find the right place to play.

**Why this priority**: Discovery is the player's entry point to the booking
flow. Without it, the court inventory has no audience.

**Independent Test**: A player can open the Explore tab, apply filters
(sport, distance, price range, surface, open now), and see a list of
matching courts with key details.

**Acceptance Scenarios**:

1. **Given** a player on the Explore page, **When** they search by sport
   type (e.g., "Tennis"), **Then** only courts offering that sport are
   shown.
2. **Given** a player on the Explore page, **When** they filter by price
   range (e.g., "$10-$30/hr"), **Then** courts within that price range
   are shown.
3. **Given** a player on the Explore page, **When** they filter by
   "Open Now", **Then** only courts currently within their operating
   hours are shown.
4. **Given** a player on the Explore page, **When** they filter by
   distance (e.g., "Nearby"), **Then** courts are sorted by proximity
   using geolocation.
5. **Given** a player viewing a court card, **When** they tap it, **Then**
   they see the full court profile with images, address, hours, pricing,
   reviews, and a "Book Now" action.

---

### User Story 3 — Player views court profile and books a time slot (Priority: P2)

As a player, I need to view a court's full profile (images, address,
operating hours, pricing, reviews) and book an available time slot so that
I can secure court time.

**Why this priority**: The court profile is the decision point before
booking. It converts discovery into action.

**Independent Test**: A player can view a court's profile, select a date,
see an availability grid, pick an available slot, and complete a booking.

**Acceptance Scenarios**:

1. **Given** a player viewing a court profile, **When** they select a
   date, **Then** they see an hourly availability grid showing
   available (green), booked (red), and blocked (grey) slots.
2. **Given** a player viewing available slots, **When** they tap an
   available slot, **Then** they see booking confirmation details
   (court, date, time, price) and can confirm.
3. **Given** a player confirming a booking, **When** the slot is
   available, **Then** the booking is created with `pending` status
   and the slot turns red in the grid.
4. **Given** a player with a confirmed booking, **When** they view
   their Bookings tab, **Then** the booking appears with court name,
   date, time, and status.

---

### User Story 4 — Court manager manages bookings and availability (Priority: P2)

As a court manager, I need to view all bookings for my courts, confirm or
cancel bookings, and block time slots for maintenance or events so that I
can manage my court operations.

**Why this priority**: Manager-side booking control is essential for
operational management after the player booking flow exists.

**Independent Test**: A court manager can view a calendar of bookings per
court, confirm pending bookings, cancel bookings, and block time slots.

**Acceptance Scenarios**:

1. **Given** a court manager on the My Courts dashboard, **When** they
   select a court, **Then** they see a calendar view with all bookings
   for that court.
2. **Given** a court manager viewing a pending booking, **When** they
   tap "Confirm", **Then** the booking status changes to `confirmed`
   and the player is notified.
3. **Given** a court manager viewing a booking, **When** they tap
   "Cancel", **Then** the booking status changes to `cancelled` and
   the slot becomes available again.
4. **Given** a court manager, **When** they block a time slot
   (maintenance, event, private), **Then** the slot is greyed out in
   the player availability grid and cannot be booked.

---

### User Story 5 — Court manager posts updates to court profile (Priority: P3)

As a court manager, I need to create posts/updates that appear on my court's
profile page so that players can see news, events, promotions, or schedule
changes.

**Why this priority**: Posts create engagement between managers and players
but are not required for the core booking flow.

**Independent Test**: A court manager can create a post with title, body,
and optional image, and it appears on the court profile page for players.

**Acceptance Scenarios**:

1. **Given** a court manager, **When** they create a post with a title
   and body, **Then** the post is saved and appears on the court
   profile page.
2. **Given** a court manager, **When** they create a post with an image,
   **Then** the image is uploaded and displayed with the post.
3. **Given** a player viewing a court profile, **When** there are posts,
   **Then** they see them in reverse-chronological order below the
   court details.

---

### Edge Cases

- What happens when a player tries to book a slot that was just booked by
  someone else? (Concurrency — reuse existing outbox pattern)
- What happens when a manager changes operating hours and existing bookings
  fall outside the new hours? (Grandfather existing bookings)
- What happens when a court is set to `maintenance` with active bookings?
  (Notify affected players, allow cancel/rebook)
- What happens when a player searches in an area with no courts?
  (Show empty state with suggestion to broaden filters)
- What happens when a manager tries to block a slot that has a confirmed
  booking? (Prevent unless booking is cancelled first)

---

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST support a `court_manager` role with venue/court
  management permissions.
- **FR-002**: System MUST enforce role-based access: only `court_manager`
  and `admin` can create/edit/delete venues and courts.
- **FR-003**: System MUST allow court managers to create venues with name,
  address, geolocation, contact info, and description.
- **FR-004**: System MUST allow court managers to add courts to venues with
  sport type, surface, skill level, pricing, and operating hours.
- **FR-005**: System MUST support court image uploads (hero image + gallery)
  using presigned URLs.
- **FR-006**: System MUST allow players to search courts by sport, location,
  price, surface, and open status.
- **FR-007**: System MUST provide a court profile page with images, address,
  hours, pricing, posts, and reviews.
- **FR-008**: System MUST provide an hourly availability grid per court
  per date showing available, booked, and blocked slots.
- **FR-009**: System MUST allow players to book available time slots with
  concurrency protection (reuse outbox pattern).
- **FR-010**: System MUST allow court managers to confirm/cancel bookings.
- **FR-011**: System MUST allow court managers to block time slots for
  maintenance, events, or private use.
- **FR-012**: System MUST allow court managers to create posts/updates on
  their court profiles.
- **FR-013**: System MUST show a role-conditional bottom navigation bar
  (Explore for players, My Courts for managers).
- **FR-014**: System MUST index courts in Elasticsearch for proximity and
  filtered search.

### Key Entities *(include if feature involves data)*

- **Venue** (extended): gains `description`, `images`, `website`
- **Court** (extended): gains `description`, `images`, `price_per_hour`,
  `phone`, `opening_hours` JSONB
- **CourtSchedule** (new): recurring weekly hours per court
- **CourtPost** (new): manager posts tied to a court
- **VenueManager** (new): junction table linking users to venues with roles
- **Booking** (existing): used for time-slot reservations

---

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A court manager can create a venue and add 3+ courts with
  full details in under 5 minutes.
- **SC-002**: A player can find a court matching their sport and location
  within 3 taps from the home screen.
- **SC-003**: A player can complete a court booking in under 30 seconds
  from court profile to confirmation.
- **SC-004**: The availability grid accurately reflects real-time booking
  status with no double-bookings under concurrent load.
- **SC-005**: Court managers can view and manage all bookings from a
  single calendar interface per court.

---

## Assumptions

- The existing event-driven booking architecture (Redis lock + outbox +
  Kafka) will be reused for court time-slot bookings.
- Media uploads will use the existing presigned URL pattern (S3/GCS
  integration is a prerequisite or will be stubbed).
- Geolocation data is available from device or manual entry.
- Pricing is flat-rate per hour (variable pricing is a future enhancement).
- The `court_manager` role is assigned by admin or during registration.
