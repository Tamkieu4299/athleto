from app.core.store import store
from app.repositories.base import InMemoryRepository


class UserRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.users, "users")
