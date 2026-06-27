from __future__ import annotations

from app.core.search import index_document, search_documents
from app.core.persistence import persistence


class SearchSyncService:
    def index_session(self, session: dict) -> None:
        index_document("sessions_and_courts", session)
        persistence.index("sessions_and_courts", session)

    def index_court(self, court: dict) -> None:
        index_document("sessions_and_courts", court)
        persistence.index("sessions_and_courts", court)

    def search(self, lat: float, lon: float, radius_km: float, sport: str | None, level: str | None) -> list[dict]:
        return search_documents("sessions_and_courts", lat, lon, radius_km, sport, level)
