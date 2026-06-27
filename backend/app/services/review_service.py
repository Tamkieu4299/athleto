from __future__ import annotations

from app.core.store import store
from app.core.persistence import persistence
from app.services.profile_service import ProfileService


class ReviewService:
    def __init__(self):
        self.profiles = ProfileService()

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
