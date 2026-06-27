from __future__ import annotations

from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import ClassPost, SessionType
from app.repositories.workspace_repository import ClassRepository
from app.services.session_service import SessionService


class ClassService:
    def __init__(self):
        self.classes = ClassRepository()
        self.sessions = SessionService()

    def create_class(self, workspace_id: str, owner_user_id: str, payload: dict) -> dict:
        session = self.sessions.create_session(
            owner_user_id,
            {
                "workspace_type": SessionType.class_session.value,
                "context_id": workspace_id,
                **payload,
            },
        )
        class_post = ClassPost(
            id=store.next_id("class"),
            workspace_id=workspace_id,
            session_id=session["id"],
            title=payload["title"],
            description=payload.get("description"),
        )
        self.classes.add(class_post)
        persistence.mirror("classes", class_post.id, class_post.model_dump())
        return class_post.model_dump() | {"session": session}

    def list_classes(self) -> list[dict]:
        return self.classes.list()
