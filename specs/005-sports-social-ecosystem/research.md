# Research: Sports Social Ecosystem

## 1. Backend Framework

- **Decision**: Use FastAPI as the backend framework.
- **Rationale**: It fits typed request/response models, makes REST contracts
  explicit, and matches the user's preference for a Python backend.
- **Alternatives considered**: Django REST Framework for built-in admin and
  broader batteries-included behavior.

## 2. Data Storage Strategy

- **Decision**: Use PostgreSQL for transactional records and MongoDB for
  flexible social/profile documents.
- **Rationale**: The product has clear ACID requirements for bookings,
  memberships, and venue inventory, while profile media, feed content, chats,
  and mission history change shape frequently.
- **Alternatives considered**: PostgreSQL only, or MongoDB only. Both were
  rejected because they would either reduce transactional safety or make
  structured booking data harder to govern.

## 3. Search and Discovery

- **Decision**: Use Elasticsearch for location-based discovery and full-text
  search.
- **Rationale**: Nearby sessions, courts, and coaches need fast geospatial and
  text filtering that is easier to serve from a dedicated search index.
- **Alternatives considered**: Postgres full-text search alone, or MongoDB
  search alone. Both are weaker for the desired discovery workflow at scale.

## 4. Synchronization Model

- **Decision**: Treat PostgreSQL as the source of truth and update
  Elasticsearch only after the relational transaction succeeds.
- **Rationale**: This preserves correctness for bookings and sessions while
  allowing search to be eventually consistent.
- **Alternatives considered**: Writing directly to Elasticsearch first, or
  using Elasticsearch as the primary record. Both violate the constitution and
  create correctness risks.

## 5. Frontend Strategy

- **Decision**: Use Flutter for mobile and React for the web dashboard.
- **Rationale**: Flutter is well suited to a single codebase mobile client,
  while React is a strong fit for an operator-oriented dashboard with calendar
  and management workflows.
- **Alternatives considered**: Flutter for web, or a single framework for all
  clients. Those options were rejected because the dashboard benefits from a
  dedicated web-first UI.

## 6. Workspace Model

- **Decision**: Model clubs, matches, sessions, and classes as one reusable
  session/workspace concept with type and context metadata.
- **Rationale**: This keeps the social graph coherent and avoids duplicated
  profile/chat/review implementations across product areas.
- **Alternatives considered**: Separate data models for each feature family.
  That would increase maintenance cost and fragment user behavior.

## 7. Media Uploads

- **Decision**: Use presigned URLs for direct client upload to object storage.
- **Rationale**: This keeps application servers out of the binary transfer
  path and aligns with the thin-client rule in the constitution.
- **Alternatives considered**: Uploading through the backend API. Rejected due
  to bandwidth, latency, and scaling concerns.

