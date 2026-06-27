from app.core.store import store
from app.repositories.base import InMemoryRepository


class SessionRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.sessions, "sessions")

    def participants(self, session_id: str) -> list[dict]:
        return store.participants[session_id]
