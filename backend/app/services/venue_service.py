from __future__ import annotations

from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Venue
from app.repositories.venue_repository import VenueRepository


class VenueService:
    def __init__(self):
        self.venues = VenueRepository()

    def create_venue(self, owner_user_id: str, payload: dict) -> dict:
        venue = Venue(id=store.next_id("venue"), owner_user_id=owner_user_id, **payload)
        self.venues.add(venue)
        persistence.mirror("venues", venue.id, venue.model_dump())
        return venue.model_dump()

    def list_venues(self) -> list[dict]:
        return self.venues.list()
