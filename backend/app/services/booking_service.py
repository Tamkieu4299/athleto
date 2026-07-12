from __future__ import annotations

import json
import logging
import uuid
from datetime import datetime

import psycopg

from app.core.exceptions import ConflictError, NotFoundError
from app.core.kafka_client import VENUE_BOOKING_TOPIC, produce
from app.core.persistence import persistence
from app.core.redis_client import get_redis
from app.core.settings import settings
from app.core.store import store
from app.events.schemas import VenueBookRequestedEvent
from app.models.entities import Booking, BookingStatus
from app.repositories.booking_repository import BookingRepository

logger = logging.getLogger(__name__)

_LOCK_TTL_MS = 30_000


class BookingService:
    def __init__(self):
        self.bookings = BookingRepository()

    async def create_booking(self, user_id: str, payload: dict) -> dict:
        court_id = payload["court_id"]
        if court_id not in store.courts:
            raise NotFoundError("Court not found")

        start_time = self._parse_dt(payload["start_time"])
        end_time = self._parse_dt(payload["end_time"])

        court = store.courts[court_id]
        venue_id = court.get("venue_id", "unknown")

        # Derive time slot bucket (30-min granularity) for the lock key
        date_slot = start_time.strftime("%Y-%m-%d")
        time_slot = start_time.strftime("%H:%M")
        lock_key = f"venue:{venue_id}:{court_id}:{date_slot}:{time_slot}"
        lock_token = str(uuid.uuid4())

        # --- Tier 1: Redis distributed lock ---
        redis = await get_redis()
        acquired = await redis.set(lock_key, lock_token, nx=True, px=_LOCK_TTL_MS)
        if not acquired:
            raise ConflictError("Court time slot is already being processed")

        # --- Write outbox row synchronously before producing to Kafka ---
        tracking_id = str(uuid.uuid4())
        try:
            async with await psycopg.AsyncConnection.connect(settings.postgres_async_dsn) as conn:
                await conn.execute(
                    """
                    INSERT INTO outbox_transactions
                        (id, event_type, aggregate_id, user_id, payload, status)
                    VALUES (%s, 'VenueBookRequested', %s, %s, %s::jsonb, 'pending')
                    """,
                    (tracking_id, court_id, user_id,
                     json.dumps({
                         "court_id": court_id,
                         "venue_id": venue_id,
                         "start_time": start_time.isoformat(),
                         "end_time": end_time.isoformat(),
                     })),
                )
        except Exception as exc:
            logger.error("Outbox write failed for booking court %s user %s: %s", court_id, user_id, exc)
            await redis.delete(lock_key)
            raise

        # --- Tier 2: produce to Kafka ---
        event = VenueBookRequestedEvent(
            tracking_id=tracking_id,
            court_id=court_id,
            venue_id=venue_id,
            user_id=user_id,
            start_time=start_time.isoformat(),
            end_time=end_time.isoformat(),
            date_slot=date_slot,
            time_slot=time_slot,
            lock_key=lock_key,
        )
        try:
            await produce(VENUE_BOOKING_TOPIC, court_id, event.model_dump())
        except Exception as exc:
            logger.error("Kafka produce failed for booking court %s user %s: %s", court_id, user_id, exc)
            await redis.delete(lock_key)
            raise

        return {
            "tracking_id": tracking_id,
            "status": "pending",
            "polling_url": f"/api/v1/transactions/{tracking_id}",
        }

    def list_bookings(self) -> list[dict]:
        return self.bookings.list()

    def list_bookings_for_court(self, court_id: str) -> list[dict]:
        return self.bookings.list_for_court(court_id)

    def update_booking_status(self, booking_id: str, status: str) -> dict:
        booking = self.bookings.get(booking_id)
        valid_statuses = ("pending", "confirmed", "cancelled")
        if status not in valid_statuses:
            from app.core.exceptions import ValidationError
            raise ValidationError(f"Invalid status. Must be one of: {', '.join(valid_statuses)}")
        return self.bookings.update(booking_id, {"status": status})

    def _parse_dt(self, value) -> datetime:
        if isinstance(value, datetime):
            return value
        return datetime.fromisoformat(str(value).replace("Z", "+00:00"))
