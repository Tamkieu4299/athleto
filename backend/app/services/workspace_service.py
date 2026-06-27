from __future__ import annotations

from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Workspace
from app.repositories.workspace_repository import WorkspaceRepository


class WorkspaceService:
    def __init__(self):
        self.workspaces = WorkspaceRepository()

    def create_workspace(self, owner_user_id: str, payload: dict) -> dict:
        workspace = Workspace(id=store.next_id("workspace"), owner_user_id=owner_user_id, **payload)
        self.workspaces.add(workspace)
        persistence.mirror("workspaces", workspace.id, workspace.model_dump())
        return workspace.model_dump()

    def list_workspaces(self) -> list[dict]:
        return self.workspaces.list()
