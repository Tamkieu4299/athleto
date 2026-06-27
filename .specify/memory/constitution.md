<!--
Sync Impact Report
Version change: template -> 1.0.0
Modified principles:
- New: I. Containerized Python Core
- New: II. Polyglot Data Ownership
- New: III. Stateless Security and RBAC
- New: IV. Workspace Reuse by Composition
- New: V. Thin Clients and Direct Media Uploads
Added sections:
- Architecture and Data Boundaries
- Governance and Quality Gates
Removed sections:
- None
Templates requiring updates:
- ⚠ .specify/templates/plan-template.md
- ⚠ .specify/templates/spec-template.md
- ⚠ .specify/templates/tasks-template.md
- ⚠ .specify/templates/commands/*.md
Follow-up TODOs:
- None
-->

# Sports Social Ecosystem Constitution

## Core Principles

### I. Containerized Python Core
The backend is the system's execution layer and MUST be implemented in Python.
It MUST run inside Docker containers so local, CI, and production environments
share the same deployment shape. The backend MAY be organized as a monolith
today and remain microservices-ready only where clear boundaries justify the
added complexity. New server-side capabilities MUST be designed to fit the
existing containerized Python core rather than creating ad hoc runtime stacks.

### II. Polyglot Data Ownership
Each storage engine has a single, explicit responsibility. PostgreSQL is the
system of record for ACID-bound entities, including user accounts, club
memberships, court bookings, and financial transactions. MongoDB stores
document-shaped and fast-evolving records such as enriched profiles,
achievement histories, media metadata, social feeds, chat history, and
activity logs. Elasticsearch is read-optimized search infrastructure for
geolocation and full-text discovery only. Mutable business state MUST NOT rely
on Elasticsearch as the source of truth.

### III. Stateless Security and RBAC
Authentication MUST be stateless and JWT-based across mobile and web clients.
All protected actions MUST enforce role-based access control, and role checks
MUST distinguish at minimum between Standard User, Coach, and Venue Owner.
Authorization decisions MUST happen on the backend, and token contents MUST
not be trusted without server-side validation. Any new privileged capability
MUST define its access rules before implementation.

### IV. Workspace Reuse by Composition
Coaching, clubs, and future collaborative experiences MUST extend the same
core Profile, Session, and Chat entities through a shared Workspace context.
Feature teams MUST reuse these shared primitives instead of duplicating
domain models for each product area. New modules MAY add specialized behavior,
but they MUST preserve the shared identity and relationships of the core
workspace entities. This rule exists to keep the social ecosystem coherent as
the product expands.

### V. Thin Clients and Direct Media Uploads
Flutter and React clients are presentational and state-management layers only.
They MUST NOT contain business rules, authority checks, or persistence logic.
Media uploads MUST use presigned URLs that send assets directly to cloud
storage such as Amazon S3. The backend stores only the asset metadata and
retrieval references in MongoDB. This keeps clients lightweight and prevents
large binary transfers from passing through application servers.

## Architecture and Data Boundaries

Booking or session creation MUST validate venue availability in PostgreSQL
before any downstream indexing or search synchronization occurs. Search indexes
MUST be derived from authoritative data, never the other way around. When a
feature needs data shape flexibility, the default choice is MongoDB for the
document record and PostgreSQL for the transactional source of truth.

## Governance and Quality Gates

The constitution is the highest-level design policy for the repository. Any
change to these principles or to their scope requires an explicit constitution
update and a corresponding version bump. Versioning follows semantic rules:
MAJOR for incompatible governance or principle changes, MINOR for new or
materially expanded principles or sections, and PATCH for clarifications or
non-semantic wording changes. All planning and implementation artifacts MUST be
checked against this constitution before work proceeds. Conflicts with these
rules block planning until the design is brought back into compliance.

**Version**: 1.0.0 | **Ratified**: 2026-05-31 | **Last Amended**: 2026-05-31
