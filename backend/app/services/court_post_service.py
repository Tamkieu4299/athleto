from __future__ import annotations

from app.core.exceptions import NotFoundError
from app.core.store import store
from app.models.entities import CourtPost
from app.repositories.venue_repository import CourtPostRepository


class CourtPostService:
    def __init__(self):
        self.posts = CourtPostRepository()

    def create_post(self, court_id: str, user_id: str, payload: dict) -> dict:
        if court_id not in store.courts:
            raise NotFoundError("Court not found")

        post = CourtPost(
            id=store.next_id("cpost"),
            court_id=court_id,
            author_user_id=user_id,
            title=payload["title"],
            body=payload["body"],
            image_url=payload.get("image_url"),
        )
        return self.posts.add(post)

    def list_posts(self, court_id: str) -> list[dict]:
        return self.posts.list_for_court(court_id)
