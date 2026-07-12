from __future__ import annotations

from app.core.exceptions import ForbiddenError, NotFoundError
from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Court
from app.repositories.venue_repository import CourtRepository
from app.services.search_sync_service import SearchSyncService


class CourtService:
    def __init__(self):
        self.courts = CourtRepository()
        self.search_sync = SearchSyncService()

    def create_court(self, venue_id: str, payload: dict) -> dict:
        court = Court(id=store.next_id("court"), venue_id=venue_id, **payload)
        self.courts.add(court)
        self.search_sync.index_court(court.model_dump())
        persistence.mirror("courts", court.id, court.model_dump())
        return court.model_dump()

    def get_court(self, court_id: str) -> dict:
        return self._attach_venue(self.courts.get(court_id))

    def update_court(self, court_id: str, user_id: str, payload: dict) -> dict:
        court = self.courts.get(court_id)
        self._check_manager_permission(user_id, court["venue_id"])
        updated = self.courts.update(court_id, payload)
        self.search_sync.index_court(updated)
        persistence.mirror("courts", court_id, updated)
        return updated

    def delete_court(self, court_id: str, user_id: str) -> dict:
        court = self.courts.get(court_id)
        self._check_manager_permission(user_id, court["venue_id"])
        updated = self.courts.update(court_id, {"status": "deleted"})
        persistence.mirror("courts", court_id, updated)
        return updated

    def add_image(self, court_id: str, user_id: str, image: dict) -> dict:
        court = self.courts.get(court_id)
        self._check_manager_permission(user_id, court["venue_id"])
        images = court.get("images", [])
        images.append(image)
        updated = self.courts.update(court_id, {"images": images})
        persistence.mirror("courts", court_id, updated)
        return updated

    def remove_image(self, court_id: str, user_id: str, asset_id: str) -> dict:
        court = self.courts.get(court_id)
        self._check_manager_permission(user_id, court["venue_id"])
        images = [img for img in court.get("images", []) if img.get("asset_id") != asset_id]
        updated = self.courts.update(court_id, {"images": images})
        persistence.mirror("courts", court_id, updated)
        return updated

    def list_courts(self) -> list[dict]:
        return [self._attach_venue(c) for c in self.courts.list() if c.get("status") != "deleted"]

    def list_venue_courts(self, venue_id: str) -> list[dict]:
        return [c for c in self.courts.list() if c["venue_id"] == venue_id and c.get("status") != "deleted"]

    def _check_manager_permission(self, user_id: str, venue_id: str) -> None:
        from app.services.venue_service import VenueService
        VenueService()._check_manager_permission(user_id, venue_id)

    def _attach_venue(self, court: dict) -> dict:
        venue = store.venues.get(court.get("venue_id"))
        if venue:
            court["venue"] = {
                "id": venue["id"],
                "name": venue.get("name", ""),
                "address": venue.get("address", ""),
            }
        return court
