from __future__ import annotations

import logging

import psycopg
from fastapi import APIRouter, Depends, HTTPException

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import TransactionStatusResponse
from app.core.settings import settings

router = APIRouter(prefix="/transactions", tags=["transactions"])
logger = logging.getLogger(__name__)


@router.get("/{tracking_id}", response_model=TransactionStatusResponse)
async def get_transaction_status(
    tracking_id: str,
    current_user: dict = Depends(get_current_user),
):
    try:
        async with await psycopg.AsyncConnection.connect(settings.postgres_async_dsn) as conn:
            result = await conn.execute(
                """
                SELECT id, event_type, aggregate_id, user_id,
                       status, failure_reason, created_at, updated_at
                FROM outbox_transactions
                WHERE id = %s
                """,
                (tracking_id,),
            )
            row = await result.fetchone()
    except Exception as exc:
        logger.error("Transaction lookup failed for %s: %s", tracking_id, exc)
        raise HTTPException(status_code=503, detail="Transaction store unavailable")

    if row is None:
        raise HTTPException(status_code=404, detail="Transaction not found")

    return {
        "tracking_id": row[0],
        "event_type": row[1],
        "aggregate_id": row[2],
        "user_id": row[3],
        "status": row[4],
        "failure_reason": row[5],
        "created_at": row[6].isoformat(),
        "updated_at": row[7].isoformat(),
    }
