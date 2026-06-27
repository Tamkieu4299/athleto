from app.core.store import store
from app.repositories.base import InMemoryRepository


class WorkspaceRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.workspaces, "workspaces")


class ClassRepository(InMemoryRepository):
    def __init__(self):
        super().__init__(store.classes, "classes")
