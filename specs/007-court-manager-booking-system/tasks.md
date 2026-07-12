# Tasks: Court Manager & Booking System

**Input**: Design documents from `/specs/007-court-manager-booking-system/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), data-model.md, contracts/api.md

**Tests**: Not requested, so this task list focuses on implementation and integration tasks only.

**Organization**: Tasks are grouped by user story so each story can be implemented and validated independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3, US4, US5)
- Include exact file paths in descriptions

---

## Phase 1: Database & Role Foundation

**Purpose**: Schema changes, new role, and access control — blocks all user stories

- [ ] T001 Create migration `003_court_manager_tables.sql` adding columns to `venues` and `courts`, new tables `venue_managers`, `court_blocks`, `court_posts` in `backend/contracts/postgres/migrations/003_court_manager_tables.sql`
- [ ] T002 [P] Add `court_manager` to `UserRole` enum in `backend/app/models/entities.py`
- [ ] T003 [P] Implement `require_role()` dependency in `backend/app/api/deps/auth.py` — takes allowed roles list, returns current user or 403
- [ ] T004 [P] Add `VenueManager` entity and service in `backend/app/models/entities.py` and `backend/app/services/venue_manager_service.py`
- [ ] T005 Update `backend/app/core/settings.py` and `.env.example` if any new env vars needed

**Checkpoint**: Role system and schema ready — user story implementation can begin

---

## Phase 2: User Story 1 — Court Manager creates venue + courts (Priority: P1)

**Goal**: A court manager can create a venue, add courts with full details, upload images, and manage operating hours.

**Independent Test**: Create venue → add 3 courts with images, hours, pricing → see them in managed list.

### Backend

- [ ] T006 [US1] Extend `VenueService` with `get_venue()`, `update_venue()`, `list_manager_venues()` in `backend/app/services/venue_service.py`
- [ ] T007 [US1] Extend `CourtService` with `create_court()`, `get_court()`, `update_court()`, `delete_court()`, `list_venue_courts()` in `backend/app/services/court_service.py`
- [ ] T008 [US1] Add venue CRUD endpoints (GET by ID, PUT) with role check in `backend/app/api/v1/venues.py`
- [ ] T009 [US1] Add court CRUD endpoints (POST under venue, GET by ID, PUT, DELETE) with role check in `backend/app/api/v1/courts.py`
- [ ] T010 [US1] Add court image presign + register endpoints in `backend/app/api/v1/courts.py`
- [ ] T011 [US1] Add `GET /api/v1/manager/venues` and `GET /api/v1/manager/stats` endpoints in `backend/app/api/v1/manager.py` (new file)
- [ ] T012 [P] [US1] Add API schemas for venue/court extended fields in `backend/app/api/v1/schemas.py`

### Mobile

- [ ] T013 [US1] Build `VenueEditorPage` — create/edit venue form (name, address, location, contact, description) in `mobile/flutter_app/lib/features/manager/venue_editor_page.dart`
- [ ] T014 [US1] Build `CourtEditorPage` — create/edit court form (name, sport, surface, level, pricing, hours, images) in `mobile/flutter_app/lib/features/manager/court_editor_page.dart`
- [ ] T015 [P] [US1] Build `MyCourtsPage` — manager dashboard listing managed venues and courts with status in `mobile/flutter_app/lib/features/manager/my_courts_page.dart`
- [ ] T016 [P] [US1] Add API client methods for venue/court CRUD in `mobile/flutter_app/lib/services/api_client.dart`
- [ ] T017 [P] [US1] Add Riverpod providers for managed venues/courts in `mobile/flutter_app/lib/state/app_state.dart`

**Checkpoint**: Court manager can create and manage venue + court inventory

---

## Phase 3: User Story 2 — Player discovers courts (Priority: P1)

**Goal**: Players can search and filter courts by sport, location, price, surface, and open status.

**Independent Test**: Open Explore → apply filters → see matching courts → tap to view profile.

### Backend

- [ ] T018 [US2] Implement court search endpoint with filters (sport, surface, price, distance, open_now) in `backend/app/api/v1/search.py`
- [ ] T019 [P] [US2] Add Elasticsearch indexing for courts (sport_type, price_per_hour, location, surface_type, status) in `backend/app/services/search_sync_service.py`
- [ ] T020 [P] [US2] Add court availability computation logic in `backend/app/services/availability_service.py` (new file) — generates slot grid from opening_hours + bookings + blocks

### Mobile

- [ ] T021 [US2] Rewrite `SearchPage` as court discovery page with sport/price/distance/surface/open_now filters and court card grid in `mobile/flutter_app/lib/features/courts/court_page.dart`
- [ ] T022 [US2] Build `CourtDetailPage` — player-facing court profile with images, address, hours, pricing, reviews, posts, "Book Now" CTA in `mobile/flutter_app/lib/features/courts/court_detail_page.dart`
- [ ] T023 [P] [US2] Add API client methods for court search and court detail in `mobile/flutter_app/lib/services/api_client.dart`

**Checkpoint**: Players can discover and view court profiles

---

## Phase 4: User Story 3 — Player books a time slot (Priority: P2)

**Goal**: Players can view availability, select a slot, and complete a booking.

**Independent Test**: View court → select date → see availability grid → tap slot → confirm → booking appears in Bookings tab.

### Backend

- [ ] T024 [US3] Add `GET /api/v1/courts/{court_id}/availability` endpoint in `backend/app/api/v1/courts.py`
- [ ] T025 [US3] Add `POST /api/v1/courts/{court_id}/bookings` endpoint (reuses outbox + Kafka pattern) in `backend/app/api/v1/bookings.py`
- [ ] T026 [P] [US3] Add `CourtBookingRequested` event type and worker handler in `backend/app/workers/venue_booking_worker.py`
- [ ] T027 [P] [US3] Add booking response schemas in `backend/app/api/v1/schemas.py`

### Mobile

- [ ] T028 [US3] Build `CourtBookPage` — date picker + hourly availability grid + slot selection + booking confirmation in `mobile/flutter_app/lib/features/courts/court_book_page.dart`
- [ ] T029 [P] [US3] Add API client methods for availability and court booking in `mobile/flutter_app/lib/services/api_client.dart`
- [ ] T030 [P] [US3] Extend `BookingPage` to show court bookings alongside session bookings in `mobile/flutter_app/lib/features/bookings/booking_page.dart`

**Checkpoint**: Full player booking flow works end-to-end

---

## Phase 5: User Story 4 — Manager manages bookings (Priority: P2)

**Goal**: Court managers can view bookings per court, confirm/cancel, and block time slots.

**Independent Test**: Open My Courts → select court → see calendar → confirm a booking → block a maintenance slot.

### Backend

- [ ] T031 [US4] Add `GET /api/v1/courts/{court_id}/bookings` (manager view) endpoint in `backend/app/api/v1/bookings.py`
- [ ] T032 [US4] Add `PUT /api/v1/bookings/{booking_id}/status` endpoint with role check in `backend/app/api/v1/bookings.py`
- [ ] T033 [US4] Add `POST /api/v1/courts/{court_id}/blocks` and `DELETE /api/v1/courts/{court_id}/blocks/{block_id}` endpoints in `backend/app/api/v1/courts.py`
- [ ] T034 [P] [US4] Implement `CourtBlockService` with overlap validation in `backend/app/services/court_block_service.py` (new file)

### Mobile

- [ ] T035 [US4] Build `BookingManagerPage` — calendar view per court with booking list, confirm/cancel actions in `mobile/flutter_app/lib/features/manager/booking_manager_page.dart`
- [ ] T036 [US4] Add block slot form (date range, reason, note) to court management in `mobile/flutter_app/lib/features/manager/court_editor_page.dart`
- [ ] T037 [P] [US4] Add API client methods for booking management and court blocks in `mobile/flutter_app/lib/services/api_client.dart`

**Checkpoint**: Managers have full operational control over bookings

---

## Phase 6: User Story 5 — Court posts (Priority: P3)

**Goal**: Court managers can create posts that appear on court profile pages.

**Independent Test**: Create a post → appears on court profile → player sees it.

### Backend

- [ ] T038 [US5] Implement `CourtPostService` with create and list in `backend/app/services/court_post_service.py` (new file)
- [ ] T039 [US5] Add `POST /api/v1/courts/{court_id}/posts` and `GET /api/v1/courts/{court_id}/posts` endpoints in `backend/app/api/v1/court_posts.py` (new file)
- [ ] T040 [P] [US5] Register court_posts router in `backend/app/api/v1/router.py`

### Mobile

- [ ] T041 [US5] Build `CourtPostsPage` — manager view to create/list posts in `mobile/flutter_app/lib/features/manager/court_posts_page.dart`
- [ ] T042 [P] [US5] Add posts section to `CourtDetailPage` in `mobile/flutter_app/lib/features/courts/court_detail_page.dart`
- [ ] T043 [P] [US5] Add API client methods for court posts in `mobile/flutter_app/lib/services/api_client.dart`

**Checkpoint**: Court profiles have manager posts

---

## Phase 7: Navigation & Integration

**Purpose**: Wire role-conditional navigation and end-to-end integration

- [ ] T044 Implement role-conditional bottom navigation in `mobile/flutter_app/lib/main.dart` — Explore for players, My Courts for managers
- [ ] T045 Add `court_manager` role option to registration flow in `mobile/flutter_app/lib/features/auth/auth_page.dart`
- [ ] T046 [P] Update `auth_controller.dart` and `app_state.dart` to expose role info for nav switching
- [ ] T047 End-to-end integration test: register as court_manager → create venue → add courts → switch to player → discover → book → verify in manager view

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Foundation)**: No dependencies — start immediately
- **Phase 2 (US1 — Court Management)**: Depends on Phase 1
- **Phase 3 (US2 — Player Discovery)**: Depends on Phase 1; can parallel with Phase 2
- **Phase 4 (US3 — Player Booking)**: Depends on Phase 2 (court data) and Phase 3 (availability endpoint)
- **Phase 5 (US4 — Manager Bookings)**: Depends on Phase 2 and Phase 4
- **Phase 6 (US5 — Court Posts)**: Depends on Phase 2; can parallel with Phases 3-5
- **Phase 7 (Navigation)**: Depends on Phase 2 (role exists)

### Parallel Opportunities

- T002-T005 can run in parallel during Phase 1
- T006-T012 (backend US1) and T018-T020 (backend US2) can run in parallel
- T013-T017 (mobile US1) and T021-T023 (mobile US2) can run in parallel
- T038-T040 (backend US5) can run in parallel with Phases 3-5
- P-tagged tasks within each phase can run in parallel

### Within Each User Story

- Backend API + services before mobile screens
- Schemas and models before services
- Services before endpoints
- Endpoints before mobile API client methods
- Mobile API client before Flutter pages

## Implementation Strategy

### Incremental Delivery

1. Complete Phase 1: Foundation (role + schema)
2. Complete Phase 2: Court manager can create inventory
3. Complete Phase 3: Players can discover courts
4. Complete Phase 4: Players can book courts
5. Complete Phase 5: Managers can manage bookings
6. Complete Phase 6: Court posts
7. Complete Phase 7: Navigation and integration
