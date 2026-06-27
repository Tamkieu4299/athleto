from __future__ import annotations

from app.core.exceptions import ConflictError, NotFoundError
from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import ApprovalMode, JoinStatus, Session, SessionType
from app.repositories.session_repository import SessionRepository
from app.services.chat_service import ChatService
from app.services.search_sync_service import SearchSyncService


class SessionService:
    def __init__(self):
        self.sessions = SessionRepository()
        self.chat_service = ChatService()
        self.search_sync = SearchSyncService()

    def create_session(self, host_user_id: str, payload: dict) -> dict:
        session = Session(
            id=store.next_id("session"),
            host_user_id=host_user_id,
            workspace_type=SessionType(payload["workspace_type"]),
            context_id=payload.get("context_id"),
            title=payload["title"],
            sport_type=payload["sport_type"],
            skill_level=payload["skill_level"],
            location=payload["location"],
            starts_at=payload["starts_at"],
            ends_at=payload["ends_at"],
            capacity=payload["capacity"],
            approval_mode=ApprovalMode(payload["approval_mode"]),
        )
        self.sessions.add(session)
        self.chat_service.get_thread(session.id)
        self.search_sync.index_session(session.model_dump())
        persistence.mirror("sessions", session.id, session.model_dump())
        return session.model_dump()

    def join_session(self, session_id: str, user_id: str) -> dict:
        session = self.sessions.get(session_id)
        participants = store.participants[session_id]
        accepted_count = sum(1 for p in participants if p["join_status"] == JoinStatus.accepted.value)
        if accepted_count >= int(session["capacity"]):
            raise ConflictError("Session capacity reached")
        existing = next((p for p in participants if p["user_id"] == user_id), None)
        if existing:
            return existing
        join_status = JoinStatus.accepted if session["approval_mode"] == ApprovalMode.auto_accept.value else JoinStatus.pending
        participant = {
            "id": store.next_id("participant"),
            "session_id": session_id,
            "user_id": user_id,
            "participant_role": "attendee",
            "join_status": join_status.value,
        }
        participants.append(participant)
        persistence.mirror("session_participants", participant["id"], participant)
        return participant

    def get_session(self, session_id: str) -> dict:
        return self.sessions.get(session_id)

    def list_sessions(self) -> list[dict]:
        return self.sessions.list()

    def session_payload(self, session_id: str) -> dict:
        session = self.get_session(session_id)
        return {**session, "participants": store.participants[session_id], "chat": self.chat_service.get_thread(session_id)}

    def list_participants(self, session_id: str) -> list[dict]:
        return list(store.participants[session_id])
