# Tasks: Sports Social Ecosystem

**Input**: Design documents from `/specs/005-sports-social-ecosystem/`

**Prerequisites**: plan.md (required), spec.md (required for user stories), research.md, data-model.md, contracts/, quickstart.md

**Tests**: Not requested, so this task list focuses on implementation and
integration tasks only.

**Organization**: Tasks are grouped by user story so each story can be
implemented and validated independently.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: Which user story this task belongs to (e.g., US1, US2, US3)
- Include exact file paths in descriptions

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Project initialization, repository structure, and runtime scaffold

- [X] T001 Create the repository layout for backend, mobile, web, infra, and feature docs in `backend/`, `mobile/flutter_app/`, `web/dashboard/`, `infra/`, and `specs/005-sports-social-ecosystem/`
- [X] T002 [P] Add the Docker runtime stack for backend services in `infra/docker-compose.yml` and `infra/Dockerfile`
- [X] T003 [P] Add backend packaging and dependency scaffolding in `backend/pyproject.toml`, `backend/README.md`, and `backend/.env.example`
- [X] T004 [P] Create the initial Flutter and React app entrypoints in `mobile/flutter_app/lib/main.dart` and `web/dashboard/src/main.tsx`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Core infrastructure that MUST be complete before any user story
work can begin

**Checkpoint**: Foundation ready - user story implementation can now begin in parallel

- [X] T005 [P] Implement backend app bootstrap and configuration loading in `backend/app/main.py` and `backend/app/core/settings.py`
- [X] T006 [P] Wire PostgreSQL, MongoDB, and Elasticsearch clients in `backend/app/core/database.py` and `backend/app/core/search.py`
- [X] T007 [P] Implement JWT authentication, RBAC guards, and request dependencies in `backend/app/core/security.py` and `backend/app/api/deps/auth.py`
- [X] T008 [P] Create the shared domain models and repository base layers in `backend/app/models/`, `backend/app/repositories/`, and `backend/app/services/`
- [X] T009 [P] Add the API router aggregation and centralized error handling in `backend/app/api/v1/router.py` and `backend/app/core/exceptions.py`
- [X] T010 [P] Add the event/sync foundation for MongoDB writes and Elasticsearch updates in `backend/app/services/sync_service.py`

---

## Phase 3: User Story 1 - Identity, Profile, and Activity History (Priority: P1)

**Goal**: Users can register, manage their profile, and publish media,
missions, and achievements into their profile history.

**Independent Test**: A user can create an account, update profile data, and
add media or activity items without needing sessions, bookings, or coaching.

### Implementation for User Story 1

- [X] T011 [US1] Build registration, login, and profile endpoints in `backend/app/api/v1/auth.py` and `backend/app/api/v1/profiles.py`
- [X] T012 [P] [US1] Implement profile persistence for achievements, missions, and media metadata in `backend/app/services/profile_service.py` and `backend/app/repositories/profile_repository.py`
- [X] T013 [P] [US1] Implement direct media upload metadata flow in `backend/app/api/v1/media.py` and `backend/app/services/media_service.py`
- [X] T014 [P] [US1] Build Flutter profile creation, editing, and timeline screens in `mobile/flutter_app/lib/features/profile/` and `mobile/flutter_app/lib/features/feed/`
- [X] T015 [P] [US1] Wire Flutter auth and profile state management in `mobile/flutter_app/lib/features/auth/` and `mobile/flutter_app/lib/state/`

**Checkpoint**: User Story 1 is independently usable as a profile-first MVP

---

## Phase 4: User Story 2 - Sessions, Discovery, Chat, and Reviews (Priority: P2)

**Goal**: Users can host sessions, discover them by location/sport/level,
join them with host-controlled approval, chat together, and review each other.

**Independent Test**: A host can create a session, attendees can search and
join it, chat can start, and reviews can be stored into profile history.

### Implementation for User Story 2

- [X] T016 [US2] Build session creation, join, and discovery endpoints in `backend/app/api/v1/sessions.py` and `backend/app/api/v1/search.py`
- [X] T017 [P] [US2] Implement session approval, capacity, and attendee registration logic in `backend/app/services/session_service.py` and `backend/app/repositories/session_repository.py`
- [X] T018 [P] [US2] Implement shared session chat and post-event review persistence in `backend/app/services/chat_service.py` and `backend/app/services/review_service.py`
- [X] T019 [P] [US2] Add Elasticsearch indexing and search sync for sessions in `backend/app/services/search_sync_service.py`
- [X] T020 [P] [US2] Build Flutter session discovery, session detail, and join screens in `mobile/flutter_app/lib/features/sessions/` and `mobile/flutter_app/lib/features/search/`
- [X] T021 [P] [US2] Build Flutter in-session chat and review screens in `mobile/flutter_app/lib/features/chat/` and `mobile/flutter_app/lib/features/reviews/`

**Checkpoint**: User Story 2 is independently usable as the core social
engagement flow

---

## Phase 5: User Story 3 - Venue Registration and Court Booking (Priority: P3)

**Goal**: Venues can register courts and users can discover and book available
courts with reliable availability checks.

**Independent Test**: A venue owner can register courts and availability, and a
user can find and book a court only when availability exists.

### Implementation for User Story 3

- [X] T022 [US3] Build venue, court, and booking endpoints in `backend/app/api/v1/venues.py`, `backend/app/api/v1/courts.py`, and `backend/app/api/v1/bookings.py`
- [X] T023 [P] [US3] Implement booking validation, court availability checks, and non-overlap rules in `backend/app/services/booking_service.py` and `backend/app/repositories/booking_repository.py`
- [X] T024 [P] [US3] Implement venue and court persistence plus search indexing hooks in `backend/app/services/venue_service.py`, `backend/app/services/court_service.py`, and `backend/app/services/search_sync_service.py`
- [X] T025 [P] [US3] Build the React venue management calendar, booking approval, and court inventory views in `web/dashboard/src/features/venues/` and `web/dashboard/src/features/bookings/`
- [X] T026 [P] [US3] Build Flutter court discovery and booking screens in `mobile/flutter_app/lib/features/courts/` and `mobile/flutter_app/lib/features/bookings/`

**Checkpoint**: User Story 3 is independently usable for venue and court
management

---

## Phase 6: User Story 4 - Coaching Workspace and Class Scheduling (Priority: P4)

**Goal**: Coaches and trainers can create a reusable workspace to publish
classes and reuse the shared profile/session model.

**Independent Test**: A coach can create a workspace, publish a class, and
manage it without reimplementing profile or session behavior.

### Implementation for User Story 4

- [X] T027 [US4] Build workspace and class endpoints in `backend/app/api/v1/workspaces.py` and `backend/app/api/v1/classes.py`
- [X] T028 [P] [US4] Implement reusable workspace composition and class publishing logic in `backend/app/services/workspace_service.py` and `backend/app/services/class_service.py`
- [X] T029 [P] [US4] Build the React coaching workspace, class scheduling, and calendar views in `web/dashboard/src/features/workspaces/` and `web/dashboard/src/features/classes/`
- [X] T030 [P] [US4] Build Flutter workspace discovery and shared session/class rendering in `mobile/flutter_app/lib/features/workspaces/` and `mobile/flutter_app/lib/features/classes/`

**Checkpoint**: User Story 4 is independently usable as the coaching and
trainer expansion path

---

## Phase 7: Polish & Cross-Cutting Concerns

**Purpose**: Improvements that affect multiple user stories

- [X] T031 [P] Update the developer quickstart and runtime notes in `specs/005-sports-social-ecosystem/quickstart.md` and `backend/README.md`
- [X] T032 [P] Add cross-cutting error handling, logging, and shared UI state cleanup in `backend/app/core/logging.py`, `backend/app/core/exceptions.py`, `mobile/flutter_app/lib/shared/`, and `web/dashboard/src/shared/`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies - can start immediately
- **Foundational (Phase 2)**: Depends on Setup completion - blocks all user stories
- **User Stories (Phase 3+)**: All depend on Foundational phase completion
  - User stories can then proceed in priority order or in parallel where staffed
- **Polish (Final Phase)**: Depends on all desired user stories being complete

### User Story Dependencies

- **User Story 1 (P1)**: Can start after Foundational; no dependency on other stories
- **User Story 2 (P2)**: Can start after Foundational; benefits from User Story 1 profile/auth primitives
- **User Story 3 (P3)**: Can start after Foundational; benefits from shared auth and search infrastructure
- **User Story 4 (P4)**: Can start after Foundational; reuses the shared profile/session model

### Within Each User Story

- Backend APIs and services before client screens
- Shared services before feature-specific UI
- Story complete before moving to the next priority

### Parallel Opportunities

- T002-T004 can run in parallel during setup
- T005-T010 can run in parallel across different backend files during the foundation phase
- T012-T015 can run in parallel after the profile APIs are defined
- T017-T021 can run in parallel after the session/search APIs are defined
- T023-T026 can run in parallel after the venue/booking APIs are defined
- T028-T030 can run in parallel after the workspace APIs are defined

## Parallel Example: User Story 2

```text
Task: "Implement session approval, capacity, and attendee registration logic in `backend/app/services/session_service.py` and `backend/app/repositories/session_repository.py`"
Task: "Implement shared session chat and post-event review persistence in `backend/app/services/chat_service.py` and `backend/app/services/review_service.py`"
Task: "Add Elasticsearch indexing and search sync for sessions in `backend/app/services/search_sync_service.py`"
Task: "Build Flutter session discovery, session detail, and join screens in `mobile/flutter_app/lib/features/sessions/` and `mobile/flutter_app/lib/features/search/`"
Task: "Build Flutter in-session chat and review screens in `mobile/flutter_app/lib/features/chat/` and `mobile/flutter_app/lib/features/reviews/`"
```

## Implementation Strategy

### MVP First

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational
3. Complete Phase 3: User Story 1
4. Stop and validate the profile-first experience

### Incremental Delivery

1. Deliver profile and identity first
2. Add sessions, discovery, chat, and reviews next
3. Add venue and court booking flows next
4. Finish with the coaching workspace expansion
5. Polish shared docs and cross-cutting runtime concerns
