from __future__ import annotations

import logging
import uuid

import psycopg

from app.core.kafka_client import VENUE_CONFIRMED_TOPIC, produce
from app.core.redis_client import get_redis
from app.core.settings import settings
from app.events.schemas import VenueBookingConfirmedEvent, VenueBookingFailedEvent
from app.workers.base_worker import BaseWorker

logger = logging.getLogger(__name__)


class VenueBookingWorker(BaseWorker):
    topic = "venue-booking-topic"

    async def handle(self, event: dict) -> None:
        tracking_id = event["tracking_id"]
        court_id = event["court_id"]
        user_id = event["user_id"]
        start_time = event["start_time"]
        end_time = event["end_time"]
        lock_key = event["lock_key"]

        async with await psycopg.AsyncConnection.connect(settings.postgres_async_dsn) as conn:

            # --- Idempotency guard ---
            async with conn.transaction():
                row = await (await conn.execute(
                    "SELECT status FROM outbox_transactions WHERE id = %s FOR UPDATE",
                    (tracking_id,),
                )).fetchone()

                if row is None:
                    logger.warning("tracking_id %s not found in outbox — skipping", tracking_id)
                    return
                if row[0] in ("confirmed", "failed", "compensated"):
                    logger.info("tracking_id %s already terminal (%s) — skipping", tracking_id, row[0])
                    return

                await conn.execute(
                    "UPDATE outbox_transactions SET status = 'processing', updated_at = NOW() WHERE id = %s",
                    (tracking_id,),
                )

            # --- Atomic SQL: insert booking only if no overlap exists ---
            # Belt-and-suspenders alongside the EXCLUDE USING gist constraint.
            booking_id = str(uuid.uuid4())
            async with conn.transaction():
                result = await conn.execute(
                    """
                    INSERT INTO bookings (id, court_id, user_id, start_time, end_time, status)
                    SELECT %s, %s, %s, %s::timestamptz, %s::timestamptz, 'confirmed'
                    WHERE NOT EXISTS (
                        SELECT 1 FROM bookings
                        WHERE court_id = %s
                          AND status = 'confirmed'
                          AND tstzrange(start_time, end_time, '[)') &&
                              tstzrange(%s::timestamptz, %s::timestamptz, '[)')
                    )
                    RETURNING id
                    """,
                    (booking_id, court_id, user_id, start_time, end_time,
                     court_id, start_time, end_time),
                )
                inserted = await result.fetchone()

            # --- Compensation: DB detected an overlap ---
            if not inserted:
                logger.warning(
                    "DB overlap detected for tracking_id %s — releasing Redis lock", tracking_id
                )
                redis = await get_redis()
                await redis.delete(lock_key)

                async with conn.transaction():
                    await conn.execute(
                        """
                        UPDATE outbox_transactions
                        SET status = 'failed', failure_reason = 'overlap_confirmed_at_db_layer',
                            updated_at = NOW()
                        WHERE id = %s
                        """,
                        (tracking_id,),
                    )

                failed_evt = VenueBookingFailedEvent(
                    tracking_id=tracking_id,
                    court_id=court_id,
                    user_id=user_id,
                    reason="overlap_confirmed_at_db_layer",
                )
                await produce(VENUE_CONFIRMED_TOPIC, court_id, failed_evt.model_dump())
                return

            # --- Success: release lock, mark confirmed, emit downstream event ---
            redis = await get_redis()
            await redis.delete(lock_key)

            async with conn.transaction():
                await conn.execute(
                    "UPDATE outbox_transactions SET status = 'confirmed', updated_at = NOW() WHERE id = %s",
                    (tracking_id,),
                )

            confirmed_evt = VenueBookingConfirmedEvent(
                tracking_id=tracking_id,
                booking_id=inserted[0],
                court_id=court_id,
                user_id=user_id,
                start_time=start_time,
                end_time=end_time,
            )
            await produce(VENUE_CONFIRMED_TOPIC, court_id, confirmed_evt.model_dump())
            logger.info("Venue booking confirmed: tracking_id=%s court=%s user=%s", tracking_id, court_id, user_id)

            # --- Dispatch notifications ---
            try:
                from app.core.store import store
                from app.services.notification_service import NotificationService

                notif_service = NotificationService()
                court = store.courts.get(court_id, {})
                court_name = court.get("name", "Court")

                # Notify the player
                notif_service.create_notification(
                    user_id=user_id,
                    notif_type="booking_confirmed",
                    title="Booking Confirmed",
                    body=f"Your booking at {court_name} is confirmed.",
                    data={"booking_id": inserted[0], "court_id": court_id, "start_time": str(start_time), "end_time": str(end_time)},
                )

                # Notify the court manager (venue owner)
                venue_id = court.get("venue_id", "")
                venue = store.venues.get(venue_id, {})
                manager_id = venue.get("owner_user_id", "")
                if manager_id and manager_id != user_id:
                    notif_service.create_notification(
                        user_id=manager_id,
                        notif_type="new_booking",
                        title="New Booking",
                        body=f"New booking at {court_name} on {str(start_time)[:10]}.",
                        data={"booking_id": inserted[0], "court_id": court_id, "player_id": user_id, "start_time": str(start_time)},
                    )
            except Exception as exc:
                logger.warning("Failed to dispatch booking notifications: %s", exc)
