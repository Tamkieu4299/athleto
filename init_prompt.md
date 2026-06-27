# Raw idea
I want to use speckit for my idea. Please help me construct consitution and specify prompt from below:



I want to make a mobile/web application as a social for sports. The application will have these features:

- A user can create/login and create his profile. The profile should include basic information(name, phone number,...) and he can share his video/images/achievement (this should be something like daily missions we created and challenge the user like Strava).

- A user can create/host a social club/session/match. This can be post into a news/space and other will search by location/sport/level and register for attendee. The host can decide to auto accept or manual verifying. All people in a club/session/match can chat together and review each other (this will be posted into one of a session in profile user)

- Court/play area can register courts, open courts and people can book court in  the system too.

- A coaching workspace for coaches and trainer can register their profiles/registration posts for classes. I thimk this one can be dynamically like just create a workspace, a user can handle their profile previously. Maybe we just need a workspace for this feature, and reuse above features like profile, session/class create

For the techstack I would:

- mobile with flutter

- web application with anything you want, maybe react if you think it is better

- backend with python

- run backend with docker

- database postgresSQL for some data, and dynamic data with Mongo or maybe ES for easy to search


This sounds like an excellent product idea. You are essentially building an all-in-one ecosystem for sports communities—combining the engagement of Strava, the scheduling of Meetup, and a marketplace for venues and coaches.

Using **SpecKit** (or a structured specification approach) is the perfect way to nail down the architecture, data flows, and technical requirements before writing code.

---

## Part 1: The App Constitution

The **Constitution** serves as the single source of truth for the project. It defines the core principles, system boundaries, and structural rules that the backend, frontend, and database must strictly follow.

```markdown
# PRODUCT CONSTITUTION: SPORTS SOCIAL ECOSYSTEM

## 1. Core System Architecture
* **Backend:** Monolithic or microservices-ready Python architecture (FastAPI or Django REST Framework) containerized entirely using Docker.
* **Database Hybrid Strategy:** * **PostgreSQL (Relational):** Core structural data requiring ACID compliance (User Accounts, Club Memberships, Court Bookings, Financial Transactions).
    * **MongoDB (Document):** Flexible, dynamic data (User Profiles with achievements, media metadata, Social Feeds, Chat History, Activity Logs).
    * **Elasticsearch (Search Engine):** Read-heavy geolocation and full-text search queries (Finding nearby clubs, matches, courts, or coaches by skill level and sport).
* **Frontends:** Cross-platform Mobile via Flutter; Web Dashboard (primarily for Venues/Coaches) via React.js.

## 2. Global Invariants & Constraints
* **Data Consistency:** Any booking or session creation must validate venue availability in PostgreSQL before being indexed in Elasticsearch.
* **Security:** JWT-based stateless authentication across mobile and web. Role-Based Access Control (RBAC) must distinguish between `Standard User`, `Coach`, and `Venue Owner`.
* **Extensibility (Workspace Principle):** Features like Coaching or Clubs must not reinvent the wheel. They must reuse the core `Profile`, `Session`, and `Chat` entities via a dynamic "Workspace" context.

## 3. Boundary Rules
* No business logic is allowed on the Flutter or React clients; the frontend is strictly a presentational and state-management layer.
* Media uploads (videos/images) must be handled via presigned URLs directly to cloud storage (e.g., AWS S3). The backend only stores the asset metadata URLs in MongoDB.

```

---

## Part 2: The SpecKit Prompts

To feed this into SpecKit or an LLM to generate precise code, database schemas, and API contracts, you need highly specific prompts. Here are the prompts broken down by layer.

### Prompt 1: Database Schema & Hybrid Strategy

> **Role:** Lead Data Architect
> **Task:** Design the hybrid database schema for a Sports Social App based on the attached **Constitution**.
> **Requirements:**
> 1. **PostgreSQL Schema:** Write SQL DDL for core tables: `users`, `venues`, `courts`, `bookings`, `club_members`. Ensure proper foreign keys, unique constraints for court bookings to prevent double-booking, and indexes on IDs.
> 2. **MongoDB Collections:** Provide JSON schema representations for `user_profiles` (including flexible arrays for sports achievements, daily missions, and media links), `social_feeds`, and `chats`.
> 3. **Elasticsearch Mapping:** Define the index mappings for a `sessions_and_courts` index. It must support `geo_point` for proximity search, text matching for `sport_type`, and keyword matching for `skill_level`.
> 4. **Sync Strategy:** Explain briefly how updates in PostgreSQL (e.g., a new court registering) sync to Elasticsearch.
> 
> 

### Prompt 2: Dockerized Backend Engine (Python)

> **Role:** Senior DevOps & Python Backend Engineer
> **Task:** Scaffold the backend production environment.
> **Requirements:**
> 1. Create a `docker-compose.yml` file containing:
> * A Python service (FastAPI preferred for performance/typing).
> * PostgreSQL (Alpine image).
> * MongoDB.
> * Elasticsearch (single-node development setup).
> 
> 
> 2. Write the standard `Dockerfile` for the Python application utilizing multi-stage builds to keep the image footprint small.
> 3. Provide the basic directory structure for the Python project following clean architecture (Routers, Services, Repositories, Models).
> 
> 

### Prompt 3: Core Feature APIs (The "Workspace" Concept)

> **Role:** Principal Backend Developer
> **Task:** Design the RESTful API endpoints for the unified "Session/Match/Class" system.
> **Context:** Per the **Constitution**, a standard user match, a club session, and a coach's training class are all the same underlying entity, differentiated by a `workspace_type` or `context_id`.
> **Requirements:**
> Provide detailed request/response payloads (JSON format) and status codes for:
> 1. `POST /api/v1/sessions` (Host creates a session. Must include toggles for `auto_accept` vs `manual_verify`).
> 2. `POST /api/v1/sessions/{id}/join` (Attendee applies).
> 3. `GET /api/v1/search` (Accepts query parameters: `lat`, `lon`, `radius_km`, `sport`, `level` to query Elasticsearch).
> 4. `POST /api/v1/reviews` (Allows attendees to review each other or the host post-event, appending to MongoDB profile data).
> 
> 

### Prompt 4: Frontend State & Component Strategy (Flutter & React)

> **Role:** Frontend Systems Architect
> **Task:** Map out the UI component reusability and state management logic.
> **Requirements:**
> 1. **Flutter (Mobile):** Define the architecture for handling real-time chat tokens, location tracking permissions, and state management (BLoC or Riverpod preferred). Show how the "Feed" widget can display both a user achievement and a nearby open match interchangeably.
> 2. **React (Web Dashboard):** Design the component tree for the "Coaching & Venue Management Workspace". Focus on calendar grid views for court availability management, booking approvals, and class scheduling.
> 
> 

---

### How to use this next:

1. Copy the **Constitution** into your project directory as `CONSTITUTION.md`.
2. Run **Prompt 1** and **Prompt 2** through your AI development tool first to get your database structures and Docker containers running.
3. Once the foundation is up, pass **Prompt 3** to generate your API endpoints.


