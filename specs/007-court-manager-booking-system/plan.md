# Implementation Plan: Court Manager & Booking System

**Branch**: `007-court-manager-booking-system` | **Date**: 2026-07-12 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/007-court-manager-booking-system/spec.md`

## Summary

Extend the existing sports social platform with a court management and
booking system. Court managers can create venues, register courts with
full details (images, schedules, pricing), and manage bookings. Players
can discover courts by sport/location/price, view court profiles, and
book time slots. The system reuses the existing event-driven booking
architecture and adds role-based navigation.

## Technical Context

**Language/Version**: Python 3.12 backend, Flutter current stable

**Primary Dependencies**: FastAPI, Pydantic, PostgreSQL, Elasticsearch,
Redis, Kafka, Docker Compose

**Storage**: PostgreSQL for venues, courts, bookings, schedules;
Elasticsearch for court discovery; MongoDB for court posts

**Testing**: pytest for backend, widget tests for Flutter

**Target Platform**: Linux/containerized backend, iOS/Android mobile

**Performance Goals**: Court search results under 200ms; availability
grid loads under 500ms; booking confirmation under 1s (async path)

**Constraints**: Reuse existing outbox/Kafka booking pattern; court
images use presigned URLs; role-based nav must not break existing flows

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- `Containerized Python Core`: pass
- `Polyglot Data Ownership`: pass
- `Stateless Security and RBAC`: pass — adding role-based access control
- `Workspace Reuse by Composition`: pass — court management is independent
- `Thin Clients and Direct Media Uploads`: pass
- `Architecture and Data Boundaries`: pass

No constitution violations identified.

## Project Structure

### Documentation (this feature)

```text
specs/007-court-manager-booking-system/
├── spec.md
├── plan.md
├── data-model.md
├── contracts/
│   └── api.md
└── tasks.md
```

### Source Code (repository root)

```text
backend/
├── app/
│   ├── api/v1/
│   │   ├── courts.py          (extend)
│   │   ├── venues.py          (extend)
│   │   ├── bookings.py        (extend)
│   │   ├── court_posts.py     (new)
│   │   └── deps/
│   │       └── auth.py        (extend with role check)
│   ├── models/entities.py     (extend)
│   ├── services/
│   │   ├── court_service.py   (extend)
│   │   ├── venue_service.py   (extend)
│   │   ├── booking_service.py (extend)
│   │   └── court_post_service.py (new)
│   └── workers/
│       └── venue_booking_worker.py (reuse)
└── contracts/postgres/
    └── migrations/
        └── 003_court_manager_tables.sql (new)

mobile/flutter_app/lib/
├── features/
│   ├── courts/
│   │   ├── court_page.dart         (rewrite — discovery)
│   │   ├── court_detail_page.dart  (new — player view)
│   │   └── court_book_page.dart    (new — booking flow)
│   ├── manager/
│   │   ├── my_courts_page.dart     (new — manager dashboard)
│   │   ├── venue_editor_page.dart  (new — create/edit venue)
│   │   ├── court_editor_page.dart  (new — create/edit court)
│   │   ├── booking_manager_page.dart (new — calendar view)
│   │   └── court_posts_page.dart   (new — manage posts)
│   └── bookings/
│       └── booking_page.dart       (extend)
├── state/app_state.dart            (extend with new providers)
├── services/api_client.dart        (extend with new endpoints)
└── main.dart                       (extend with role-conditional nav)
```

## Phase 0: Research Decisions

1. **Reuse existing booking architecture**: The Redis lock + outbox +
   Kafka pattern from spec 006 handles concurrency correctly. Court
   time-slot booking will use the same flow with a different event
   type (`CourtBookingRequested`).

2. **CourtSchedule as JSONB vs table**: Use a JSONB column on the Court
   entity (`opening_hours`) with a structure like
   `{"mon": {"open": "08:00", "close": "22:00"}, "tue": ...}`. This
   avoids a separate table for simple recurring schedules and matches
   the existing flexible-data patterns.

3. **VenueManager junction table**: Required for multi-manager support.
   A venue can have multiple managers, and a manager can manage
   multiple venues. The existing `Venue.owner_user_id` remains for
   ownership; `VenueManager` adds management delegation.

4. **Court images**: Use the existing presigned URL media flow. Store
   image metadata as JSONB array on the Court entity
   (`images: [{url, alt, sort_order}]`).

5. **Role assignment**: `court_manager` role is assigned during
   registration (optional role selector) or by admin. The role
   controls which nav items and API endpoints are accessible.

6. **Availability grid**: Generated server-side by querying confirmed
   bookings + blocked slots for a court+date, then filling the gaps
   with the court's operating hours. Returns a list of slots with
   status (`available`, `booked`, `blocked`).

## Phase 1: Design Output

The following artifacts define the implementation:

- `data-model.md` defines schema changes and new entities.
- `contracts/api.md` defines the REST surface for court management,
  discovery, availability, and booking.
- `tasks.md` breaks down implementation into ordered, parallelizable
  tasks.

## Complexity Tracking

No constitution violations identified.
