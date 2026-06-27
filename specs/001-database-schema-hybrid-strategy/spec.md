# Feature Specification: Database Schema & Hybrid Strategy

**Feature Branch**: `001-database-schema-hybrid-strategy`

**Created**: 2026-05-31

**Status**: Draft

**Input**: User description: "Design the hybrid database schema for a Sports Social App based on the attached Constitution."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Core transactional schema (Priority: P1)

As a platform engineer, I need the core relational schema defined so that user,
venue, court, booking, and club membership data can be stored with reliable
constraints.

**Why this priority**: Without the core relational model, the application
cannot safely create bookings or enforce ownership and membership rules.

**Independent Test**: The schema can be validated by running the DDL and
attempting representative inserts, updates, and conflicting booking writes.

**Acceptance Scenarios**:

1. **Given** a valid venue and court, **When** a booking is created for an
   available time slot, **Then** the record is accepted and constrained by the
   foreign keys and uniqueness rules.
2. **Given** an existing court booking for the same time range, **When** a
   second conflicting booking is attempted, **Then** the database rejects the
   write.

---

### User Story 2 - Flexible social profile storage (Priority: P2)

As a product engineer, I need document-style collections for profiles, feeds,
and chats so that social content can evolve without frequent schema migrations.

**Why this priority**: Social features depend on flexible data shapes and
rich metadata that are not well suited to rigid relational tables.

**Independent Test**: JSON schemas can be validated against sample documents
covering profile achievements, media links, feed entries, and message history.

**Acceptance Scenarios**:

1. **Given** a profile with multiple achievements and media items, **When**
   the document is validated, **Then** the schema accepts the nested arrays.
2. **Given** a feed item or chat payload with optional metadata, **When** it is
   validated, **Then** the document remains compatible with the collection
   schema.

---

### User Story 3 - Search index synchronization (Priority: P3)

As a search-oriented engineer, I need an Elasticsearch mapping and sync
strategy so that venue and session discovery can support proximity and text
queries.

**Why this priority**: Discovery is critical to user growth, but it must remain
derived from authoritative transactional data.

**Independent Test**: The mapping can be validated by indexing sample venue
and session records and querying them by location, sport, and skill level.

**Acceptance Scenarios**:

1. **Given** a newly registered court in PostgreSQL, **When** the sync process
   runs, **Then** the search index receives a corresponding update.
2. **Given** a nearby search query, **When** Elasticsearch is queried, **Then**
   results are returned using geo and text matching fields.

### Edge Cases

- What happens when a booking is inserted for a court that no longer exists?
- How does the system handle stale search data while PostgreSQL remains the
  source of truth?
- What happens when a profile document contains optional arrays with zero
  items?
- How does the sync pipeline recover if Elasticsearch is temporarily
  unavailable?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Define PostgreSQL tables for `users`, `venues`, `courts`,
  `bookings`, and `club_members`.
- **FR-002**: Enforce foreign key relationships between the transactional
  tables so that dependent records cannot exist without their parents.
- **FR-003**: Prevent double-booking by constraining overlapping court
  reservations for the same court and time window.
- **FR-004**: Add indexes on primary identifiers and other lookup columns used
  by booking, membership, and venue lookup paths.
- **FR-005**: Define MongoDB JSON schemas for `user_profiles`, `social_feeds`,
  and `chats`.
- **FR-006**: Support flexible arrays in `user_profiles` for sports
  achievements, daily missions, and media links.
- **FR-007**: Define an Elasticsearch mapping for a `sessions_and_courts`
  index with geo, text, and keyword fields suitable for discovery.
- **FR-008**: Describe a synchronization strategy that propagates authoritative
  relational updates into Elasticsearch after the relational write succeeds.

### Key Entities *(include if feature involves data)*

- **User**: A platform account that participates in bookings, clubs, and
  social activity.
- **Venue**: A physical location that owns courts and hosts sessions.
- **Court**: A bookable playing surface associated with a venue.
- **Booking**: A time-bound reservation for a court.
- **ClubMember**: A user-to-club membership record.
- **UserProfile**: A flexible social identity record with achievements and
  media metadata.
- **SocialFeed**: A document representing social activity or updates.
- **Chat**: A conversation record with message history.
- **SearchIndexEntry**: A discoverable representation of courts and sessions.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: The transactional schema can be created from scratch in a clean
  database environment without manual intervention.
- **SC-002**: A conflicting court booking is rejected every time in validation
  tests.
- **SC-003**: Sample MongoDB documents for profiles, feeds, and chats validate
  successfully against their schemas.
- **SC-004**: A newly created court appears in the search index after the sync
  workflow completes.

## Assumptions

- PostgreSQL is the system of record for bookings and memberships.
- MongoDB is used for social and flexible profile data only.
- Elasticsearch is a derived read model and is not the source of truth.
- The application has a separate sync mechanism that runs after successful
  relational writes.
