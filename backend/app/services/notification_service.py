from __future__ import annotations

import logging
from datetime import datetime, timezone

from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Notification

logger = logging.getLogger(__name__)

_FCM_APP = None


def _get_fcm_app():
    global _FCM_APP
    if _FCM_APP is not None:
        return _FCM_APP
    try:
        import firebase_admin
        from app.core.settings import settings

        cred_path = getattr(settings, "firebase_credentials_path", "")
        if not cred_path:
            logger.info("Firebase credentials not configured — push disabled")
            return None
        cred = firebase_admin.credentials.Certificate(cred_path)
        _FCM_APP = firebase_admin.initialize_app(cred)
        return _FCM_APP
    except Exception as exc:
        logger.warning("Firebase init failed — push disabled: %s", exc)
        return None


def _send_fcm_push(fcm_token: str, title: str, body: str, data: dict | None = None) -> bool:
    app = _get_fcm_app()
    if app is None or not fcm_token:
        return False
    try:
        from firebase_admin import messaging

        message = messaging.Message(
            notification=messaging.Notification(title=title, body=body),
            data={k: str(v) for k, v in (data or {}).items()},
            token=fcm_token,
        )
        messaging.send(message, app=app)
        return True
    except Exception as exc:
        logger.warning("FCM push failed: %s", exc)
        return False


class NotificationService:
    def create_notification(self, user_id: str, notif_type: str, title: str, body: str, data: dict | None = None) -> dict:
        notif = Notification(
            id=store.next_id("notif"),
            user_id=user_id,
            type=notif_type,
            title=title,
            body=body,
            data=data or {},
        )
        notif_dict = notif.model_dump()
        store.notifications[user_id].append(notif_dict)
        persistence.mirror("notifications", notif.id, notif_dict)

        # Attempt push
        user = store.users.get(user_id, {})
        fcm_token = user.get("fcm_token", "")
        if fcm_token:
            _send_fcm_push(fcm_token, title, body, data)

        return notif_dict

    def list_notifications(self, user_id: str, unread_only: bool = False, limit: int = 50) -> dict:
        notifs = store.notifications.get(user_id, [])
        if unread_only:
            notifs = [n for n in notifs if not n.get("read")]
        notifs = sorted(notifs, key=lambda n: n.get("created_at", ""), reverse=True)
        unread_count = sum(1 for n in store.notifications.get(user_id, []) if not n.get("read"))
        return {
            "notifications": notifs[:limit],
            "unread_count": unread_count,
        }

    def mark_read(self, user_id: str, notification_id: str) -> dict:
        for n in store.notifications.get(user_id, []):
            if n["id"] == notification_id:
                n["read"] = True
                persistence.mirror("notifications", notification_id, n)
                return {"ok": True}
        from app.core.exceptions import NotFoundError
        raise NotFoundError("Notification not found")

    def mark_all_read(self, user_id: str) -> dict:
        count = 0
        for n in store.notifications.get(user_id, []):
            if not n.get("read"):
                n["read"] = True
                count += 1
        return {"ok": True, "marked": count}

    def register_fcm_token(self, user_id: str, fcm_token: str) -> dict:
        from app.core.store import store
        user = store.users.get(user_id)
        if not user:
            from app.core.exceptions import NotFoundError
            raise NotFoundError("User not found")
        user["fcm_token"] = fcm_token
        persistence.mirror("users", user_id, user)
        return {"ok": True}
