import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_router
from app.core.kafka_client import close_producer, get_producer
from app.core.logging import configure_logging
from app.core.redis_client import close_redis, get_redis
from app.core.settings import settings
from app.core.store import store
from app.models.entities import JoinStatus
from app.services.auth_service import AuthService
from app.services.club_seed import seed_club_if_missing
from app.services.seed import seed_data

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    configure_logging()
    seed_data()
    seed_club_if_missing()
    AuthService().seed_admin()

    if not settings.light_stack:
        # --- Redis: connect and seed slot counters for all sessions ---
        try:
            redis = await get_redis()
            for session_id, session in store.sessions.items():
                accepted = sum(
                    1 for p in store.participants[session_id]
                    if p.get("join_status") == JoinStatus.accepted.value
                )
                remaining = max(int(session["capacity"]) - accepted, 0)
                await redis.set(f"session:{session_id}:slots", remaining, nx=True)
            logger.info("Redis slot counters seeded for %d sessions", len(store.sessions))
        except Exception as exc:
            logger.warning("Redis unavailable at startup — slot counters not seeded: %s", exc)

        try:
            await get_producer()
        except Exception as exc:
            logger.warning("Kafka unavailable at startup — producer not connected: %s", exc)
    else:
        logger.info("Light stack: skipping Redis and Kafka startup (community mode)")

    yield

    if not settings.light_stack:
        await close_redis()
        await close_producer()


app = FastAPI(title="Tennis Community API", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(api_router)


@app.get("/health")
def health():
    return {"status": "ok"}
