# Implementation Plan: Venue/Court Images, Reviews & Ratings, Push Notifications

**Branch**: `008-venue-court-images-reviews-notifications` | **Date**: 2026-07-12 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/008-venue-court-images-reviews-notifications/spec.md`

## Summary

Implement three tightly coupled features: (1) venue/court image upload via presigned URLs with Flutter gallery display, (2) player reviews and ratings per court with average aggregation, and (3) push notifications via FCM for booking status changes. Images feed into the court profile experience, reviews display on the same profile, and notifications close the booking loop.

## Technical Context

**Language/Version**: Python 3.12 backend, Flutter current stable

**Primary Dependencies**: FastAPI, Pydantic, PostgreSQL, Redis, Kafka, Docker Compose, S3/GCS (presigned URLs), Firebase Cloud Messaging

**Storage**: PostgreSQL for reviews/notifications; S3/GCS for images; in-memory store for dev fallback

**Testing**: pytest for backend, integration tests for full flow

**Target Platform**: Linux/containerized backend, iOS/Android mobile

**Performance Goals**: Presigned URL generation under 100ms; review submission under 200ms; push notification delivery under 5s; image gallery lazy-load under 500ms

**Constraints**: Image upload must work with or without S3 configured (fallback to local file serving for dev). Push notifications require Firebase project. Reviews require completed booking.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

- `Containerized Python Core`: pass
- `Polyglot Data Ownership`: pass
- `Stateless Security and RBAC`: pass — only court managers can upload images to their courts, only players with bookings can review
- `Workspace Reuse by Composition`: pass
- `Thin Clients and Direct Media Uploads`: pass — presigned URLs, client uploads directly to storage
- `Architecture and Data Boundaries`: pass

No constitution violations identified.

## Project Structure

### Documentation (this feature)

```text
specs/008-venue-court-images-reviews-notifications/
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
│   │   ├── media.py              (extend — venue/court image presign)
│   │   ├── reviews.py            (extend — court reviews + rating)
│   │   └── notifications.py      (new — notification list/read)
│   ├── core/
│   │   ├── storage.py            (new — S3 presigned URL generation)
│   │   └── settings.py           (extend — S3/FCM config)
│   ├── models/entities.py        (extend — CourtReview, Notification, User.fcm_token)
│   ├── services/
│   │   ├── media_service.py      (extend — presign with real S3)
│   │   ├── review_service.py     (extend — court reviews + avg rating)
│   │   └── notification_service.py (new — FCM push dispatch)
│   └── workers/
│       └── venue_booking_worker.py (extend — emit notification on confirm/cancel)
└── contracts/postgres/
    └── migrations/
        └── 004_court_reviews_notifications.sql (new)

mobile/flutter_app/lib/
├── features/
│   ├── courts/
│   │   ├── court_detail_page.dart  (extend — image gallery + review section)
│   │   └── court_review_page.dart  (new — write review form)
│   ├── manager/
│   │   ├── venue_editor_page.dart  (extend — image upload)
│   │   └── court_editor_page.dart  (extend — image upload)
│   ├── notifications/
│   │   └── notifications_page.dart (new — notification list)
│   └── host/
│       └── host_page.dart          (extend — notification badge + wiring)
├── state/app_state.dart            (extend — notifications, reviews providers)
├── services/api_client.dart        (extend — image/review/notification methods)
└── pubspec.yaml                    (extend — image_picker, cached_network_image)
```

## Phase 0: Research Decisions

1. **Presigned URL flow**: Client calls `POST /api/v1/media/presign` with filename/content_type → backend generates presigned PUT URL → client uploads directly to S3/GCS → client calls `POST /api/v1/venues/{id}/images` or `POST /api/v1/courts/{id}/images` to register the image. Without S3 configured, fall back to local file serving via a dev upload endpoint.

2. **Court reviews vs session reviews**: Extend the existing `Review` entity to support an optional `court_id` field (nullable for backward compatibility). Add a `CourtReview` aggregate that computes avg rating per court. A player can only review a court once per completed booking.

3. **Average rating computation**: Compute on read (not cached) for simplicity. The review list endpoint returns `avg_rating` and `review_count` alongside the reviews. In-memory store supports this via aggregation.

4. **FCM push dispatch**: Backend sends push via `firebase-admin` SDK after booking status changes. The venue booking worker emits a `BookingConfirmedEvent` or `BookingCancelledEvent` which triggers notification dispatch. Token is stored per-user (latest wins).

5. **Image storage schema**: Images stored as JSONB array on Venue/Court `images` field: `[{url, alt, sort_order, asset_id}]`. The `url` is the final S3/GCS URL. `sort_order` determines display order.

6. **Dev fallback for images**: Without S3 configured, `POST /api/v1/media/upload` accepts multipart file upload and serves images from local filesystem. Presigned URL endpoint returns `NotImplementedError` in dev mode.

## Phase 1: Design Output

The following artifacts define the implementation:

- `data-model.md` defines schema changes and new entities.
- `contracts/api.md` defines the REST surface for image upload, reviews, ratings, and notifications.
- `tasks.md` breaks down implementation into ordered, parallelizable tasks.

## Complexity Tracking

No constitution violations identified.
