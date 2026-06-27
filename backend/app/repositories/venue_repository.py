from app.core.store import store
from app.repositories.base import InMemoryRepository


class VenueRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.venues, "venues")


class CourtRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.courts, "courts")
