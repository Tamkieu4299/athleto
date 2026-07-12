from __future__ import annotations

import json
import logging
import uuid

import psycopg

from app.core.exceptions import ConflictError, NotFoundError
from app.core.kafka_client import MATCH_REGISTRATION_TOPIC, produce
from app.core.persistence import persistence
from app.core.redis_client import get_redis
from app.core.settings import settings
from app.core.store import store
from app.events.schemas import UserJoinRequestedEvent
from app.models.entities import ApprovalMode, JoinStatus, Session, SessionType
from app.repositories.session_repository import SessionRepository
from app.services.chat_service import ChatService
from app.services.search_sync_service import SearchSyncService

logger = logging.getLogger(__name__)

# Atomic Lua script: check slot counter and decrement in one operation.
# Returns: 1 = slot reserved, 0 = no slots (reject), -1 = key missing (cold Redis)
_LUA_SLOT_DECR = """
local slots = redis.call("GET", KEYS[1])
if slots == false then return -1 end
local n = tonumber(slots)
if n <= 0 then return 0 end
redis.call("DECR", KEYS[1])
return 1
"""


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

    async def join_session(self, session_id: str, user_id: str) -> dict:
        session = self.sessions.get(session_id)
        participants = store.participants[session_id]
        approval_mode = session["approval_mode"]

        # --- Tier 1: Redis atomic slot check ---
        redis = await get_redis()
        slot_key = f"session:{session_id}:slots"

        # Seed the slot key if it doesn't exist yet (NX = only if absent)
        accepted_count = sum(1 for p in participants if p["join_status"] == JoinStatus.accepted.value)
        remaining = max(int(session["capacity"]) - accepted_count, 0)
        await redis.set(slot_key, remaining, nx=True)

        result = await redis.eval(_LUA_SLOT_DECR, 1, slot_key)

        if result == 0:
            raise ConflictError("Session capacity reached")

        if result == -1:
            # Cold Redis fallback — check in-memory store directly
            logger.warning("Redis slot key missing for session %s — falling back to in-memory check", session_id)
            if accepted_count >= int(session["capacity"]):
                raise ConflictError("Session capacity reached")

        # --- Write outbox row synchronously before producing to Kafka ---
        tracking_id = str(uuid.uuid4())
        try:
            async with await psycopg.AsyncConnection.connect(settings.postgres_async_dsn) as conn:
                await conn.execute(
                    """
                    INSERT INTO outbox_transactions
                        (id, event_type, aggregate_id, user_id, payload, status)
                    VALUES (%s, 'UserJoinRequested', %s, %s, %s::jsonb, 'pending')
                    """,
                    (tracking_id, session_id, user_id,
                     json.dumps({"session_id": session_id, "user_id": user_id})),
                )
        except Exception as exc:
            # Outbox write failed — restore the Redis counter and surface the error
            logger.error("Outbox write failed for session %s user %s: %s", session_id, user_id, exc)
            await redis.incr(slot_key)
            raise

        # --- Tier 2: produce to Kafka ---
        event = UserJoinRequestedEvent(
            tracking_id=tracking_id,
            session_id=session_id,
            user_id=user_id,
            approval_mode=approval_mode,
        )
        try:
            await produce(MATCH_REGISTRATION_TOPIC, session_id, event.model_dump())
        except Exception as exc:
            logger.error("Kafka produce failed for session %s user %s: %s", session_id, user_id, exc)
            await redis.incr(slot_key)
            raise

        return {
            "tracking_id": tracking_id,
            "status": "pending",
            "polling_url": f"/api/v1/transactions/{tracking_id}",
        }

    def get_session(self, session_id: str) -> dict:
        return self.sessions.get(session_id)

    def list_sessions(self) -> list[dict]:
        return self.sessions.list()

    def session_payload(self, session_id: str) -> dict:
        session = self.get_session(session_id)
        return {**session, "participants": store.participants[session_id], "chat": self.chat_service.get_thread(session_id)}

    def list_participants(self, session_id: str) -> list[dict]:
        return list(store.participants[session_id])

    def my_sessions(self, user_id: str) -> list[dict]:
        """Sessions the user has joined (accepted or pending)."""
        user_session_ids = set()
        for sid, participants in store.participants.items():
            for p in participants:
                if p["user_id"] == user_id and p["join_status"] in ("accepted", "pending"):
                    user_session_ids.add(sid)
                    break

        results = []
        for sid in sorted(user_session_ids):
            session = self.get_session(sid)
            participants = store.participants[sid]
            accepted = [p for p in participants if p["join_status"] == "accepted"]
            host = store.users.get(session["host_user_id"], {})
            results.append({
                **session,
                "participant_count": len(accepted),
                "host_name": host.get("display_name", "Unknown"),
            })
        return results

    def hosted_sessions(self, user_id: str) -> list[dict]:
        """Sessions the user is hosting, with participant details."""
        results = []
        for session in self.sessions.list():
            if session["host_user_id"] != user_id:
                continue
            sid = session["id"]
            participants = store.participants[sid]
            pending = [p for p in participants if p["join_status"] == "pending"]
            accepted = [p for p in participants if p["join_status"] == "accepted"]
            results.append({
                **session,
                "participants": participants,
                "pending_count": len(pending),
                "participant_count": len(accepted),
            })
        return results

    def update_participant_status(self, session_id: str, user_id: str, new_status: str, host_user_id: str) -> dict:
        """Host accepts or rejects a pending participant."""
        session = self.get_session(session_id)
        if session["host_user_id"] != host_user_id:
            from app.core.exceptions import ForbiddenError
            raise ForbiddenError("Only the host can manage participants")

        participants = store.participants[session_id]
        participant = None
        for p in participants:
            if p["user_id"] == user_id:
                participant = p
                break
        if not participant:
            from app.core.exceptions import NotFoundError
            raise NotFoundError("Participant not found")

        if participant["join_status"] != "pending":
            from app.core.exceptions import ConflictError
            raise ConflictError(f"Participant is already {participant['join_status']}")

        participant["join_status"] = new_status
        persistence.mirror("participants", f"{session_id}:{user_id}", participant)

        if new_status == "accepted":
            # Restore slot if it was auto-decremented on join
            self._restore_slot_on_accept(session_id)

        # Send notification to user
        from app.services.notification_service import NotificationService
        notif_service = NotificationService()
        host_name = store.users.get(host_user_id, {}).get("display_name", "Host")
        if new_status == "accepted":
            notif_service.create_notification(
                user_id,
                "session_accepted",
                "You're in!",
                f"{host_name} accepted your request to join \"{session['title']}\"",
                {"session_id": session_id},
            )
        else:
            notif_service.create_notification(
                user_id,
                "session_rejected",
                "Request declined",
                f"{host_name} declined your request to join \"{session['title']}\"",
                {"session_id": session_id},
            )

        # Post system message to session chat
        status_text = "accepted" if new_status == "accepted" else "removed"
        target_user_name = store.users.get(user_id, {}).get("display_name", "A player")
        self.chat_service.post_message(session_id, "system", f"{target_user_name} was {status_text} by the host")

        return participant

    async def _restore_slot_on_accept(self, session_id: str) -> None:
        try:
            redis = await get_redis()
            slot_key = f"session:{session_id}:slots"
            await redis.incr(slot_key)
        except Exception:
            pass
