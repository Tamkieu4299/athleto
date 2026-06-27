from __future__ import annotations

from math import asin, cos, radians, sin, sqrt

from app.core.persistence import persistence
from app.core.store import store


def _distance_km(lat1: float, lon1: float, lat2: float, lon2: float) -> float:
    r = 6371.0
    dlat = radians(lat2 - lat1)
    dlon = radians(lon2 - lon1)
    a = sin(dlat / 2) ** 2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon / 2) ** 2
    return 2 * r * asin(sqrt(a))


def index_document(index_name: str, document: dict) -> None:
    document = dict(document)
    document["indexed_at"] = document.get("indexed_at")
    store.search_index[index_name].append(document)


def search_documents(index_name: str, lat: float, lon: float, radius_km: float, sport: str | None, level: str | None) -> list[dict]:
    elastic_results = persistence.search(index_name, lat, lon, radius_km, sport, level)
    if elastic_results:
        return elastic_results

    results: list[dict] = []
    for doc in store.search_index.get(index_name, []):
        location = doc.get("location") or {}
        if not location:
            continue
        doc_lat = float(location.get("lat", 0))
        doc_lon = float(location.get("lon", 0))
        if _distance_km(lat, lon, doc_lat, doc_lon) > radius_km:
            continue
        if sport and sport.lower() not in str(doc.get("sport_type", "")).lower():
            continue
        if level and str(doc.get("skill_level", "")).lower() != level.lower():
            continue
        enriched = dict(doc)
        enriched["distance_km"] = round(_distance_km(lat, lon, doc_lat, doc_lon), 2)
        results.append(enriched)
    results.sort(key=lambda item: item["distance_km"])
    return results
