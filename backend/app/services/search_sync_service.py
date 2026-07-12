from __future__ import annotations

import math
from datetime import datetime

from app.core.search import index_document, search_documents
from app.core.persistence import persistence
from app.core.store import store


def _haversine_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    R = 6371.0
    dlat = math.radians(lat2 - lat1)
    dlon = math.radians(lon2 - lon1)
    a = math.sin(dlat / 2) ** 2 + math.cos(math.radians(lat1)) * math.cos(math.radians(lat2)) * math.sin(dlon / 2) ** 2
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))


def _is_court_open_now(court: dict) -> bool:
    opening_hours = court.get("opening_hours", {})
    if not opening_hours:
        return True
    now = datetime.now()
    day_names = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"]
    day_key = day_names[now.weekday()]
    day_schedule = opening_hours.get(day_key)
    if not day_schedule or day_schedule.get("closed"):
        return False
    current_time = now.strftime("%H:%M")
    open_time = day_schedule.get("open", "00:00")
    close_time = day_schedule.get("close", "23:59")
    return open_time <= current_time <= close_time


class SearchSyncService:
    def index_session(self, session: dict) -> None:
        index_document("sessions_and_courts", session)
        persistence.index("sessions_and_courts", session)

    def index_court(self, court: dict) -> None:
        index_document("sessions_and_courts", court)
        persistence.index("sessions_and_courts", court)

    def search(self, lat: float, lon: float, radius_km: float, sport: str | None, level: str | None, surface: str | None = None, min_price: float | None = None, max_price: float | None = None, open_now: bool | None = None) -> list[dict]:
        try:
            return search_documents("sessions_and_courts", lat, lon, radius_km, sport, level)
        except Exception:
            return self._in_memory_search(lat, lon, radius_km, sport, level, surface, min_price, max_price, open_now)

    def _in_memory_search(self, lat: float, lon: float, radius_km: float, sport: str | None, level: str | None, surface: str | None, min_price: float | None, max_price: float | None, open_now: bool | None) -> list[dict]:
        results = []
        for court in store.courts.values():
            court_location = court.get("location", {})
            court_lat = court_location.get("lat")
            court_lon = court_location.get("lon")
            if court_lat is None or court_lon is None:
                continue
            distance = _haversine_km(lat, lon, court_lat, court_lon)
            if distance > radius_km:
                continue
            if sport and court.get("sport_type", "").lower() != sport.lower():
                continue
            if level and court.get("skill_level", "").lower() != level.lower():
                continue
            if surface and (court.get("surface_type") or "").lower() != surface.lower():
                continue
            price = court.get("price_per_hour")
            if min_price is not None and (price is None or price < min_price):
                continue
            if max_price is not None and (price is None or price > max_price):
                continue
            if open_now and not _is_court_open_now(court):
                continue
            results.append({
                "id": court["id"],
                "entity_type": "court",
                "title": court.get("name"),
                "sport_type": court.get("sport_type"),
                "skill_level": court.get("skill_level"),
                "surface_type": court.get("surface_type"),
                "price_per_hour": court.get("price_per_hour"),
                "location": court.get("location"),
                "description": court.get("description"),
                "distance_km": round(distance, 2),
                "status": court.get("status"),
            })
        results.sort(key=lambda r: r.get("distance_km") or 9999)
        return results
