from __future__ import annotations

from datetime import datetime

from app.core.exceptions import ConflictError, NotFoundError
from app.core.store import store
from app.models.entities import CourtBlock
from app.repositories.venue_repository import CourtBlockRepository


class CourtBlockService:
    def __init__(self):
        self.blocks = CourtBlockRepository()

    def create_block(self, court_id: str, user_id: str, payload: dict) -> dict:
        if court_id not in store.courts:
            raise NotFoundError("Court not found")

        start_time = payload["start_time"]
        end_time = payload["end_time"]

        if hasattr(start_time, "isoformat"):
            start_time = start_time.isoformat()
        if hasattr(end_time, "isoformat"):
            end_time = end_time.isoformat()

        if self.blocks.has_overlap(court_id, start_time, end_time):
            raise ConflictError("Block overlaps with an existing block")

        block = CourtBlock(
            id=store.next_id("cblock"),
            court_id=court_id,
            start_time=payload["start_time"],
            end_time=payload["end_time"],
            reason=payload["reason"],
            note=payload.get("note"),
            created_by=user_id,
        )
        return self.blocks.add(block)

    def list_blocks(self, court_id: str) -> list[dict]:
        return self.blocks.list_for_court(court_id)

    def delete_block(self, court_id: str, block_id: str, user_id: str) -> bool:
        block = self.blocks.get(block_id)
        if not block or block["court_id"] != court_id:
            raise NotFoundError("Block not found")
        return self.blocks.delete(block_id)
