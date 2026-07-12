from __future__ import annotations

from app.core.exceptions import ForbiddenError, NotFoundError
from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Venue
from app.repositories.venue_repository import VenueRepository, VenueManagerRepository


class VenueService:
    def __init__(self):
        self.venues = VenueRepository()
        self.managers = VenueManagerRepository()

    def create_venue(self, owner_user_id: str, payload: dict) -> dict:
        venue = Venue(id=store.next_id("venue"), owner_user_id=owner_user_id, **payload)
        self.venues.add(venue)
        # Auto-register owner as manager
        from app.models.entities import VenueManager
        manager = VenueManager(
            id=store.next_id("vm"),
            user_id=owner_user_id,
            venue_id=venue.id,
            role="owner",
        )
        self.managers.add(manager)
        persistence.mirror("venues", venue.id, venue.model_dump())
        return venue.model_dump()

    def get_venue(self, venue_id: str) -> dict:
        return self.venues.get(venue_id)

    def update_venue(self, venue_id: str, user_id: str, payload: dict) -> dict:
        venue = self.venues.get(venue_id)
        self._check_manager_permission(user_id, venue_id)
        updated = self.venues.update(venue_id, payload)
        persistence.mirror("venues", venue_id, updated)
        return updated

    def add_image(self, venue_id: str, user_id: str, image: dict) -> dict:
        venue = self.venues.get(venue_id)
        self._check_manager_permission(user_id, venue_id)
        images = venue.get("images", [])
        images.append(image)
        updated = self.venues.update(venue_id, {"images": images})
        persistence.mirror("venues", venue_id, updated)
        return updated

    def remove_image(self, venue_id: str, user_id: str, asset_id: str) -> dict:
        venue = self.venues.get(venue_id)
        self._check_manager_permission(user_id, venue_id)
        images = [img for img in venue.get("images", []) if img.get("asset_id") != asset_id]
        updated = self.venues.update(venue_id, {"images": images})
        persistence.mirror("venues", venue_id, updated)
        return updated

    def list_venues(self) -> list[dict]:
        return self.venues.list()

    def list_manager_venues(self, user_id: str) -> list[dict]:
        manager_records = self.managers.find_by_user(user_id)
        venue_ids = {m["venue_id"] for m in manager_records}
        return [v for v in self.venues.list() if v["id"] in venue_ids]

    def get_manager_stats(self, user_id: str) -> dict:
        manager_records = self.managers.find_by_user(user_id)
        venue_ids = {m["venue_id"] for m in manager_records}
        courts = [c for c in store.courts.values() if c.get("venue_id") in venue_ids]
        court_ids = {c["id"] for c in courts}
        bookings = [b for b in store.bookings.values() if b.get("court_id") in court_ids]
        from datetime import datetime, timezone
        now = datetime.now(timezone.utc)
        upcoming = [b for b in bookings if hasattr(b.get("start_time"), "timestamp") and b["start_time"] >= now]
        pending = [b for b in bookings if b.get("status") == "pending"]
        return {
            "total_venues": len(venue_ids),
            "total_courts": len(courts),
            "upcoming_bookings": len(upcoming),
            "pending_confirmations": len(pending),
        }

    def _check_manager_permission(self, user_id: str, venue_id: str) -> None:
        venue = self.venues.get(venue_id)
        if venue["owner_user_id"] == user_id:
            return
        if self.managers.is_manager(user_id, venue_id):
            return
        raise ForbiddenError("You are not a manager of this venue")
