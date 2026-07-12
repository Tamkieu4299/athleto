from app.core.store import store
from app.repositories.base import InMemoryRepository


class BookingRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.bookings, "bookings")

    def list_for_court(self, court_id: str) -> list[dict]:
        return [b for b in self.list() if b.get("court_id") == court_id]
