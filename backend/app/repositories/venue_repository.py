from app.core.store import store
from app.repositories.base import InMemoryRepository


class VenueRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.venues, "venues")


class CourtRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.courts, "courts")


class VenueManagerRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.venue_managers, "venue_managers")

    def find_by_venue(self, venue_id: str) -> list[dict]:
        return [m for m in self.collection.values() if m["venue_id"] == venue_id]

    def find_by_user(self, user_id: str) -> list[dict]:
        return [m for m in self.collection.values() if m["user_id"] == user_id]

    def is_manager(self, user_id: str, venue_id: str) -> bool:
        return any(
            m["user_id"] == user_id and m["venue_id"] == venue_id
            for m in self.collection.values()
        )


class CourtBlockRepository:
    def __init__(self):
        self.collection = store.court_blocks

    def add(self, block) -> dict:
        self.collection[block.id] = block.model_dump()
        return self.collection[block.id]

    def get(self, block_id: str) -> dict | None:
        return self.collection.get(block_id)

    def list_for_court(self, court_id: str) -> list[dict]:
        return [b for b in self.collection.values() if b["court_id"] == court_id]

    def delete(self, block_id: str) -> bool:
        if block_id in self.collection:
            del self.collection[block_id]
            return True
        return False

    def has_overlap(self, court_id: str, start_time, end_time, exclude_block_id: str | None = None) -> bool:
        for b in self.collection.values():
            if b["court_id"] != court_id:
                continue
            if exclude_block_id and b["id"] == exclude_block_id:
                continue
            b_start = b["start_time"]
            b_end = b["end_time"]
            if hasattr(b_start, "timestamp"):
                b_start = b_start.isoformat()
            if hasattr(b_end, "timestamp"):
                b_end = b_end.isoformat()
            if str(b_start) < str(end_time) and str(b_end) > str(start_time):
                return True
        return False


class CourtPostRepository:
    def __init__(self):
        self.collection = store.court_posts

    def add(self, post) -> dict:
        post_dict = post.model_dump()
        if post.court_id not in self.collection:
            self.collection[post.court_id] = []
        self.collection[post.court_id].append(post_dict)
        return post_dict

    def list_for_court(self, court_id: str) -> list[dict]:
        posts = self.collection.get(court_id, [])
        return sorted(posts, key=lambda p: p.get("published_at", ""), reverse=True)
