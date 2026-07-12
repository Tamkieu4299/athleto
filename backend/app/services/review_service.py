from __future__ import annotations

from app.core.exceptions import ConflictError, ForbiddenError, NotFoundError, ValidationError
from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import CourtReview
from app.services.profile_service import ProfileService


class ReviewService:
    def __init__(self):
        self.profiles = ProfileService()

    # --- Session-based reviews (existing) ---

    def create_review(self, session_id: str, reviewer_user_id: str, reviewed_user_id: str, rating: int, comment: str | None = None) -> dict:
        review = {
            "id": store.next_id("review"),
            "session_id": session_id,
            "reviewer_user_id": reviewer_user_id,
            "reviewed_user_id": reviewed_user_id,
            "rating": rating,
            "comment": comment,
        }
        store.reviews[session_id].append(review)
        self.profiles.append_activity(reviewed_user_id, {"kind": "review", **review})
        persistence.mirror("reviews", review["id"], review)
        return review

    def list_reviews(self, session_id: str | None = None) -> list[dict]:
        if session_id is not None:
            return list(store.reviews[session_id])
        results: list[dict] = []
        for reviews in store.reviews.values():
            results.extend(reviews)
        return results

    # --- Court reviews (new) ---

    def create_court_review(self, court_id: str, user_id: str, booking_id: str, rating: int, comment: str | None = None) -> dict:
        if court_id not in store.courts:
            raise NotFoundError("Court not found")

        # Validate: must have a confirmed booking at this court
        booking = store.bookings.get(booking_id)
        if not booking or booking.get("court_id") != court_id:
            raise ValidationError("No confirmed booking found for this court")
        if booking.get("user_id") != user_id:
            raise ForbiddenError("You can only review your own bookings")
        if booking.get("status") != "confirmed":
            raise ValidationError("You can only review after a completed booking")

        # Validate: one review per booking per user
        existing = store.court_reviews.get(court_id, [])
        for r in existing:
            if r["user_id"] == user_id and r["booking_id"] == booking_id:
                raise ConflictError("You have already reviewed this booking")

        review = CourtReview(
            id=store.next_id("court_review"),
            court_id=court_id,
            user_id=user_id,
            booking_id=booking_id,
            rating=rating,
            comment=comment,
        )
        review_dict = review.model_dump()
        store.court_reviews[court_id].append(review_dict)
        self.profiles.append_activity(user_id, {"kind": "court_review", **review_dict})
        persistence.mirror("court_reviews", review.id, review_dict)
        return review_dict

    def list_court_reviews(self, court_id: str) -> dict:
        reviews = store.court_reviews.get(court_id, [])
        if not reviews:
            return {"avg_rating": 0.0, "review_count": 0, "reviews": []}
        total = sum(r["rating"] for r in reviews)
        return {
            "avg_rating": round(total / len(reviews), 1),
            "review_count": len(reviews),
            "reviews": reviews,
        }

    def list_user_reviews(self, user_id: str) -> list[dict]:
        results: list[dict] = []
        for court_id, reviews in store.court_reviews.items():
            for r in reviews:
                if r["user_id"] == user_id:
                    court = store.courts.get(court_id, {})
                    results.append({
                        **r,
                        "court_name": court.get("name", "Unknown Court"),
                    })
        results.sort(key=lambda r: r.get("created_at", ""), reverse=True)
        return results
