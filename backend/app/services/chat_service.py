from __future__ import annotations

from app.core.store import store
from app.core.persistence import persistence


class ChatService:
    def get_thread(self, session_id: str) -> dict:
        if session_id not in store.chats:
            store.chats[session_id] = {"id": store.next_id("chat"), "session_id": session_id, "messages": []}
        persistence.mirror("chats", store.chats[session_id]["id"], store.chats[session_id])
        return store.chats[session_id]

    def post_message(self, session_id: str, user_id: str, text: str, media_url: str | None = None) -> dict:
        thread = self.get_thread(session_id)
        message = {
            "id": store.next_id("msg"),
            "user_id": user_id,
            "message_text": text,
            "media_url": media_url,
        }
        thread["messages"].append(message)
        persistence.mirror("chats", thread["id"], thread)
        return message
