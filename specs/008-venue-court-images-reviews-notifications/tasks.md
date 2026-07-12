# Tasks: Venue/Court Images, Reviews & Ratings, Push Notifications

**Branch**: `008-venue-court-images-reviews-notifications` | **Date**: 2026-07-12 | **Spec**: [spec.md](./spec.md)

## Phase 1 — Backend: Image Storage & Upload (T001–T006)

### T001 — Add S3 presigned URL generation to `core/storage.py`
Create `backend/app/core/storage.py` with a function that generates presigned PUT URLs using `boto3`. Requires `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `S3_BUCKET`, `AWS_REGION` in settings. Graceful fallback: if not configured, raise `NotImplementedError`.

**Depends**: None
**Files**: `backend/app/core/storage.py`, `backend/app/core/settings.py`

### T002 — Extend `settings.py` with S3/FCM config
Add `s3_access_key`, `s3_secret_key`, `s3_bucket`, `s3_region`, `fcm_credentials_path` (or inline JSON) to `Settings`. All optional with `""` default (not required, since these are optional features).

**Depends**: None
**Files**: `backend/app/core/settings.py`, `backend/.env.example`

### T003 — Fix `media_service.py` presign to use real S3
Replace the `NotImplementedError` in `presign()` with actual presigned URL generation via `storage.py`. Keep fallback: if S3 not configured, return `NotImplementedError` with clear message.

**Depends**: T001, T002
**Files**: `backend/app/services/media_service.py`

### T004 — Add dev file upload endpoint `POST /api/v1/media/upload`
Create a multipart file upload endpoint that saves to local `uploads/` directory. Returns the local URL. This is the dev fallback when S3 is not configured. Add `uploads/` to `.gitignore`.

**Depends**: None
**Files**: `backend/app/api/v1/media.py`

### T005 — Add venue/court image register + delete endpoints
- `POST /api/v1/venues/{venue_id}/images` — append image metadata to venue's `images` JSONB array.
- `DELETE /api/v1/venues/{venue_id}/images/{asset_id}` — remove image from array.
- `POST /api/v1/courts/{court_id}/images` — same for courts.
- `DELETE /api/v1/courts/{court_id}/images/{asset_id}` — same for courts.
- All require `court_manager` role + venue ownership check.

**Depends**: None
**Files**: `backend/app/api/v1/venues.py`, `backend/app/api/v1/courts.py`, `backend/app/api/v1/schemas.py`

### T006 — Add image schemas to `schemas.py`
Add `ImageRegisterRequest` (asset_id, url, alt, sort_order) and include `images` field in `VenueCreateRequest`, `VenueUpdateRequest`, `CourtCreateRequest`, `CourtUpdateRequest`.

**Depends**: None
**Files**: `backend/app/api/v1/schemas.py`

---

## Phase 2 — Backend: Court Reviews & Ratings (T007–T012)

### T007 — Create migration `004_court_reviews_notifications.sql`
Add `court_reviews` table with unique constraint on `(user_id, booking_id)`, `notifications` table, and `users.fcm_token` column.

**Depends**: None
**Files**: `backend/contracts/postgres/migrations/004_court_reviews_notifications.sql`

### T008 — Add `CourtReview` and `Notification` entities
Add to `entities.py`:
- `CourtReview`: id, court_id, user_id, booking_id, rating (1-5), comment, created_at
- `Notification`: id, user_id, type, title, body, data (dict), read, created_at

**Depends**: None
**Files**: `backend/app/models/entities.py`

### T009 — Add store collections for court_reviews and notifications
Add `court_reviews: dict[str, list[dict]]` and `notifications: dict[str, list[dict]]` to `AppStore`.

**Depends**: None
**Files**: `backend/app/core/store.py`

### T010 — Create `review_service.py` court review methods
Extend `ReviewService` (or create new methods):
- `create_court_review(court_id, user_id, booking_id, rating, comment)` — validates completed booking exists, validates no duplicate review, creates review, appends to user activity.
- `list_court_reviews(court_id)` — returns reviews + computed `avg_rating` and `review_count`.
- `list_user_reviews(user_id)` — returns reviews by this user.

**Depends**: T008, T009
**Files**: `backend/app/services/review_service.py`

### T011 — Add court review API endpoints
- `POST /api/v1/courts/{court_id}/reviews` — create review (requires auth + completed booking).
- `GET /api/v1/courts/{court_id}/reviews` — list reviews with avg rating (public).
- `GET /api/v1/users/me/reviews` — list user's own reviews (requires auth).

**Depends**: T010
**Files**: `backend/app/api/v1/reviews.py`, `backend/app/api/v1/schemas.py`

### T012 — Add court review schemas
- `CourtReviewCreateRequest`: booking_id, rating (1-5), comment (optional)
- `CourtReviewResponse`: id, court_id, user_id, booking_id, rating, comment, created_at
- `CourtReviewsListResponse`: avg_rating, review_count, reviews[]

**Depends**: None
**Files**: `backend/app/api/v1/schemas.py`

---

## Phase 3 — Backend: Push Notifications (T013–T017)

### T013 — Create `notification_service.py` with FCM dispatch
Create service that:
- `send_push(fcm_token, title, body, data)` — sends via `firebase_admin.messaging.send()`.
- `create_notification(user_id, type, title, body, data)` — stores in-memory + dispatches push.
- Graceful fallback: if FCM not configured, log warning and skip push.

**Depends**: T002, T008, T009
**Files**: `backend/app/services/notification_service.py`

### T014 — Add FCM token registration endpoint
- `POST /api/v1/notifications/register` — stores `fcm_token` on the user entity.

**Depends**: T008
**Files**: `backend/app/api/v1/notifications.py` (new), `backend/app/api/v1/schemas.py`

### T015 — Add notification list/read endpoints
- `GET /api/v1/notifications` — list notifications with unread_count.
- `PUT /api/v1/notifications/{id}/read` — mark as read.
- `PUT /api/v1/notifications/read-all` — mark all as read.

**Depends**: T009
**Files**: `backend/app/api/v1/notifications.py`, `backend/app/api/v1/schemas.py`

### T016 — Add notification schemas
- `RegisterFCMTokenRequest`: fcm_token, platform (optional)
- `NotificationResponse`: id, type, title, body, data, read, created_at
- `NotificationsListResponse`: notifications[], unread_count

**Depends**: None
**Files**: `backend/app/api/v1/schemas.py`

### T017 — Wire notifications into venue booking worker
After booking is confirmed/cancelled in `venue_booking_worker.py`, call `NotificationService.create_notification()` for both the player and the court manager.

**Depends**: T013
**Files**: `backend/app/workers/venue_booking_worker.py`

---

## Phase 4 — Backend: Register & Test (T018–T020)

### T018 — Register notifications router in `router.py`
Add `from app.api.v1 import notifications` and `api_router.include_router(notifications.router)`.

**Depends**: T014, T015
**Files**: `backend/app/api/v1/router.py`

### T019 — Add `firebase-admin` to `requirements.txt`
Add `firebase-admin>=6.5.0` to backend dependencies. If not installing Firebase yet, use a mock/stub for push dispatch.

**Depends**: None
**Files**: `backend/requirements.txt` (or `pyproject.toml`)

### T020 — Backend integration tests
Write pytest tests for:
- Image presign (mock S3)
- Venue/court image register + delete
- Court review create + list + avg rating
- Duplicate review prevention
- Notification create + list + mark read
- FCM token registration

**Depends**: T001–T018
**Files**: `backend/tests/test_008_images_reviews_notifications.py`

---

## Phase 5 — Flutter: Image Upload (T021–T026)

### T021 — Add `image_picker` and `cached_network_image` to `pubspec.yaml`
Add `image_picker: ^1.0.0` and `cached_network_image: ^3.3.0` to dependencies.

**Depends**: None
**Files**: `mobile/flutter_app/pubspec.yaml`

### T022 — Add image upload methods to `api_client.dart`
- `presignUpload(filename, contentType)` → returns presigned URL + asset_id.
- `uploadImage(filePath)` → multipart upload to dev endpoint.
- `registerVenueImage(venueId, assetId, url, alt, sortOrder)`.
- `deleteVenueImage(venueId, assetId)`.
- `registerCourtImage(courtId, assetId, url, alt, sortOrder)`.
- `deleteCourtImage(courtId, assetId)`.

**Depends**: None
**Files**: `mobile/flutter_app/lib/services/api_client.dart`

### T023 — Create `ImagePickerWidget` reusable component
A reusable widget that wraps `image_picker` with upload logic: pick image → presign or upload → register on entity. Shows upload progress and error states.

**Depends**: T021, T022
**Files**: `mobile/flutter_app/lib/widgets/image_picker_widget.dart` (new)

### T024 — Add image upload to `venue_editor_page.dart`
After venue is created/saved, show an image section with the `ImagePickerWidget`. Allow adding/removing images. Images persist on save.

**Depends**: T023
**Files**: `mobile/flutter_app/lib/features/manager/venue_editor_page.dart`

### T025 — Add image upload to `court_editor_page.dart`
Same as venue editor but for courts.

**Depends**: T023
**Files**: `mobile/flutter_app/lib/features/manager/court_editor_page.dart`

### T026 — Render image gallery in `court_detail_page.dart`
Replace the placeholder image icon (lines 90-144) with a real image gallery using `CachedNetworkImage` and a horizontal `PageView` or carousel. Lazy load images.

**Depends**: T021
**Files**: `mobile/flutter_app/lib/features/courts/court_detail_page.dart`

---

## Phase 6 — Flutter: Reviews & Ratings (T027–T031)

### T027 — Add review methods to `api_client.dart`
- `createCourtReview(courtId, bookingId, rating, comment)`.
- `listCourtReviews(courtId)` → returns avg_rating, review_count, reviews.
- `listUserReviews()`.

**Depends**: None
**Files**: `mobile/flutter_app/lib/services/api_client.dart`

### T028 — Add review providers to `app_state.dart`
- `courtReviewsProvider(courtId)` — fetches reviews + avg rating.
- `userReviewsProvider` — fetches user's own reviews.

**Depends**: T027
**Files**: `mobile/flutter_app/lib/state/app_state.dart`

### T029 — Create `court_review_page.dart` — write review form
A new page with:
- Star rating input (tap to select 1-5 stars).
- Optional comment text field.
- Submit button that calls `createCourtReview()`.
- Navigation from court detail page (shown only if user has a completed booking and hasn't reviewed yet).

**Depends**: T027, T028
**Files**: `mobile/flutter_app/lib/features/courts/court_review_page.dart` (new)

### T030 — Add review section to `court_detail_page.dart`
Below the court posts section, add:
- Average rating display (stars + count).
- "Write a Review" button (conditional on booking status).
- List of recent reviews (3 most recent with "See all" link).

**Depends**: T028, T029
**Files**: `mobile/flutter_app/lib/features/courts/court_detail_page.dart`

### T031 — Remove hardcoded fallback data from `review_page.dart`
Replace the 3 hardcoded dummy reviews with the real `courtReviewsProvider` data. Add empty state when no reviews exist.

**Depends**: T028
**Files**: `mobile/flutter_app/lib/features/reviews/review_page.dart`

---

## Phase 7 — Flutter: Push Notifications (T032–T036)

### T032 — Add `firebase_messaging` to `pubspec.yaml`
Add `firebase_messaging: ^14.7.0` and `flutter_local_notifications: ^17.0.0` to dependencies.

**Depends**: None
**Files**: `mobile/flutter_app/pubspec.yaml`

### T033 — Add notification methods to `api_client.dart`
- `registerFCMToken(token, platform)`.
- `listNotifications(unreadOnly)`.
- `markNotificationRead(id)`.
- `markAllNotificationsRead()`.

**Depends**: None
**Files**: `mobile/flutter_app/lib/services/api_client.dart`

### T034 — Create FCM initialization in `main.dart`
On app startup:
- Request notification permissions.
- Get FCM token and register with backend.
- Set up `FirebaseMessaging.onMessage` listener for foreground messages.
- Set up `FirebaseMessaging.onBackgroundMessage` handler.

**Depends**: T032, T033
**Files**: `mobile/flutter_app/lib/main.dart`

### T035 — Create `notifications_page.dart`
A new page showing:
- List of notifications with type icon, title, body, time.
- Unread indicator (dot/badge).
- Tap to mark as read and navigate to relevant booking/court.
- "Mark all read" button in app bar.

**Depends**: T033
**Files**: `mobile/flutter_app/lib/features/notifications/notifications_page.dart` (new)

### T036 — Wire notification icon in `host_page.dart`
Replace the dead `onPressed: () {}` on the notification icon (line 92) with navigation to `NotificationsPage`. Add unread count badge to the icon.

**Depends**: T035
**Files**: `mobile/flutter_app/lib/features/host/host_page.dart`

---

## Phase 8 — Integration & Testing (T037–T040)

### T037 — End-to-end image upload test
Test: presign → upload → register on court → verify court response includes image → delete image → verify removed.

**Depends**: T001–T006, T021–T026
**Files**: `backend/tests/test_008_images_e2e.py`

### T038 — End-to-end review test
Test: create booking → confirm → create review → verify avg rating updated → attempt duplicate review → verify rejection.

**Depends**: T007–T012, T027–T031
**Files**: `backend/tests/test_008_reviews_e2e.py`

### T039 — End-to-end notification test
Test: confirm booking → verify notification created → list notifications → mark read → verify read status.

**Depends**: T013–T018, T032–T036
**Files**: `backend/tests/test_008_notifications_e2e.py`

### T040 — Flutter integration test
Full flow: register → create venue/court → upload images → player searches → views court with images → books → reviews → receives notification.

**Depends**: T037–T039
**Files**: `mobile/flutter_app/integration_test/008_images_reviews_notifications_test.dart`
