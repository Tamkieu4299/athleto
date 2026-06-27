from app.core.store import store
from app.repositories.base import InMemoryRepository


class ProfileRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.profiles, "profiles")
