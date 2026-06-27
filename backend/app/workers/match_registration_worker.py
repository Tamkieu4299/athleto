from __future__ import annotations

import logging
import uuid

import psycopg

from app.core.kafka_client import MATCH_CONFIRMED_TOPIC, produce
from app.core.redis_client import get_redis
from app.core.settings import settings
from app.events.schemas import MatchRegistrationConfirmedEvent, MatchRegistrationFailedEvent
from app.workers.base_worker import BaseWorker

logger = logging.getLogger(__name__)


class MatchRegistrationWorker(BaseWorker):
    topic = "match-registration-topic"

    async def handle(self, event: dict) -> None:
        tracking_id = event["tracking_id"]
        session_id = event["session_id"]
        user_id = event["user_id"]
        approval_mode = event["approval_mode"]
        join_status = "accepted" if approval_mode == "auto_accept" else "pending"
        slot_key = f"session:{session_id}:slots"

        async with await psycopg.AsyncConnection.connect(settings.postgres_async_dsn) as conn:

            # --- Idempotency guard: skip already-terminal transactions ---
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

            # --- Atomic SQL: insert participant + increment joined_count ---
            # Uses a CTE so both operations succeed or neither does.
            participant_id = str(uuid.uuid4())
            async with conn.transaction():
                result = await conn.execute(
                    """
                    WITH inserted AS (
                        INSERT INTO session_participants
                            (id, session_id, user_id, participant_role, join_status)
                        VALUES (%s, %s, %s, 'attendee', %s)
                        ON CONFLICT (session_id, user_id) DO NOTHING
                        RETURNING id
                    ),
                    updated AS (
                        UPDATE sessions
                        SET joined_count = joined_count + 1
                        WHERE id = %s
                          AND joined_count < capacity
                          AND EXISTS (SELECT 1 FROM inserted)
                        RETURNING id
                    )
                    SELECT
                        (SELECT id FROM inserted)  AS participant_id,
                        (SELECT id FROM updated)   AS session_updated
                    """,
                    (participant_id, session_id, user_id, join_status, session_id),
                )
                row = await result.fetchone()
                db_participant_id = row[0] if row else None
                session_updated = row[1] if row else None

            # --- Compensation: DB rejected the write ---
            if not db_participant_id or not session_updated:
                logger.warning(
                    "DB rejected match registration for tracking_id %s — compensating Redis", tracking_id
                )
                redis = await get_redis()
                await redis.incr(slot_key)

                async with conn.transaction():
                    await conn.execute(
                        """
                        UPDATE outbox_transactions
                        SET status = 'failed', failure_reason = 'capacity_exhausted_at_db_layer',
                            updated_at = NOW()
                        WHERE id = %s
                        """,
                        (tracking_id,),
                    )

                failed_evt = MatchRegistrationFailedEvent(
                    tracking_id=tracking_id,
                    session_id=session_id,
                    user_id=user_id,
                    reason="capacity_exhausted_at_db_layer",
                )
                await produce(MATCH_CONFIRMED_TOPIC, session_id, failed_evt.model_dump())
                return

            # --- Success: mark confirmed and emit downstream event ---
            async with conn.transaction():
                await conn.execute(
                    "UPDATE outbox_transactions SET status = 'confirmed', updated_at = NOW() WHERE id = %s",
                    (tracking_id,),
                )

            confirmed_evt = MatchRegistrationConfirmedEvent(
                tracking_id=tracking_id,
                session_id=session_id,
                participant_id=db_participant_id,
                user_id=user_id,
                join_status=join_status,
            )
            await produce(MATCH_CONFIRMED_TOPIC, session_id, confirmed_evt.model_dump())
            logger.info("Match registration confirmed: tracking_id=%s session=%s user=%s", tracking_id, session_id, user_id)
