# Feature Specification: Core Feature APIs

**Feature Branch**: `003-workspace-session-api`

**Created**: 2026-05-31

**Status**: Draft

**Input**: User description: "Design the RESTful API endpoints for the unified Session/Match/Class system."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Host creates a unified session (Priority: P1)

As a host, I need to create a session that can represent a match, club event,
or coaching class so that the same workflow supports multiple workspace types.

**Why this priority**: Creation is the entry point for the entire unified
session model.

**Independent Test**: The endpoint can be tested by sending a valid creation
request and verifying the returned session payload and status code.

**Acceptance Scenarios**:

1. **Given** a valid authenticated host, **When** a session is created, **Then**
   the API returns a new session record with the requested workspace type.
2. **Given** a session configuration with manual verification, **When** the
   session is created, **Then** the attendee flow reflects that approval mode.

---

### User Story 2 - Attendees join a session (Priority: P2)

As an attendee, I need to apply to join a session so that hosts can manage
capacity and approval rules consistently.

**Why this priority**: Join flows are required for participation and capacity
management.

**Independent Test**: The join endpoint can be exercised with open and
restricted sessions to confirm the correct responses.

**Acceptance Scenarios**:

1. **Given** an open session, **When** an attendee joins, **Then** the request
   is accepted according to the session policy.
2. **Given** a manual-approval session, **When** an attendee joins, **Then**
   the request is recorded as pending until the host reviews it.

---

### User Story 3 - Discovery and reputation flows (Priority: P3)

As a participant, I need discovery and review endpoints so that I can find
nearby opportunities and provide post-event feedback.

**Why this priority**: Discovery and reputation improve engagement after the
core session lifecycle is in place.

**Independent Test**: Search and review requests can be tested independently
with sample sessions and profile updates.

**Acceptance Scenarios**:

1. **Given** a location and sport filter, **When** a search request is issued,
   **Then** matching sessions and courts are returned in proximity order.
2. **Given** a completed event, **When** a review is submitted, **Then** the
   feedback is appended to the participant profile history.

### Edge Cases

- What happens when a host toggles between auto-accept and manual verification?
- How does the system respond when a session reaches capacity during a join
  request?
- What happens when a search request omits one of the optional filters?
- How are duplicate or conflicting reviews handled?

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: Provide an endpoint for creating unified sessions with a
  workspace type and approval mode.
- **FR-002**: Support attendee join requests for both open and manually
  approved sessions.
- **FR-003**: Return stable response payloads and HTTP status codes for
  creation, join, search, and review flows.
- **FR-004**: Provide a search endpoint that accepts location and discovery
  parameters and returns matched sessions and courts.
- **FR-005**: Provide a review endpoint that records post-event feedback and
  appends it to participant profile data.
- **FR-006**: Preserve the underlying unified session model across matches,
  club sessions, and coaching classes.

### Key Entities *(include if feature involves data)*

- **Session**: The unified event record representing a match, club activity, or
  class.
- **JoinRequest**: A participant application to join a session.
- **SearchResult**: A discoverable session or court returned by search.
- **Review**: Post-event feedback associated with a participant or host.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: A host can create a valid session and receive a usable response
  payload on the first attempt.
- **SC-002**: Join requests consistently reflect the session's approval mode.
- **SC-003**: Nearby search requests return relevant results for valid
  location inputs.
- **SC-004**: Reviews are preserved in participant profile history without
  losing prior entries.

## Assumptions

- Authentication is already available and attaches the caller's role.
- The unified session model is already accepted as the product's core event
  abstraction.
- Search results are powered by a separate discovery index.
- Profile updates from reviews are stored in a document-oriented profile model.
