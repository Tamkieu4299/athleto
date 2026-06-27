from __future__ import annotations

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

    def list_courts(self) -> list[dict]:
        return self.courts.list()
