from __future__ import annotations

from app.core.exceptions import NotFoundError
from app.core.persistence import persistence


class InMemoryRepository:
    def __init__(self, collection: dict[str, dict], entity_type: str):
        self.collection = collection
        self.entity_type = entity_type
        self._hydrate_from_persistence()

    def _hydrate_from_persistence(self) -> None:
        if self.collection:
            return
        for item in persistence.fetch_records(self.entity_type):
            self.collection[item["id"]] = item

    def add(self, entity) -> dict:
        self.collection[entity.id] = entity.model_dump()
        persistence.mirror(self.entity_type, entity.id, self.collection[entity.id])
        return self.collection[entity.id]

    def get(self, entity_id: str) -> dict:
        if entity_id not in self.collection:
            item = persistence.fetch_record(self.entity_type, entity_id)
            if item is not None:
                self.collection[entity_id] = item
        if entity_id not in self.collection:
            raise NotFoundError(f"Entity '{entity_id}' was not found")
        return self.collection[entity_id]

    def list(self) -> list[dict]:
        self._hydrate_from_persistence()
        return list(self.collection.values())

    def update(self, entity_id: str, payload: dict) -> dict:
        if entity_id not in self.collection:
            raise NotFoundError(f"Entity '{entity_id}' was not found")
        self.collection[entity_id].update(payload)
        persistence.mirror(self.entity_type, entity_id, self.collection[entity_id])
        return self.collection[entity_id]
