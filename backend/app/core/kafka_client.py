from __future__ import annotations

import json
import logging
from aiokafka import AIOKafkaProducer

from app.core.settings import settings

logger = logging.getLogger(__name__)

# Topic names
MATCH_REGISTRATION_TOPIC = "match-registration-topic"
VENUE_BOOKING_TOPIC = "venue-booking-topic"
MATCH_CONFIRMED_TOPIC = "match-confirmed-topic"
VENUE_CONFIRMED_TOPIC = "venue-confirmed-topic"

_producer: AIOKafkaProducer | None = None


async def get_producer() -> AIOKafkaProducer:
    global _producer
    if _producer is None:
        _producer = AIOKafkaProducer(
            bootstrap_servers=settings.kafka_bootstrap_servers,
            value_serializer=lambda v: json.dumps(v).encode("utf-8"),
            key_serializer=lambda k: k.encode("utf-8") if k else None,
            acks="all",
            enable_idempotence=True,
        )
        await _producer.start()
        logger.info("Kafka producer started, brokers=%s", settings.kafka_bootstrap_servers)
    return _producer


async def produce(topic: str, key: str, value: dict) -> None:
    producer = await get_producer()
    await producer.send_and_wait(topic, key=key, value=value)
    logger.debug("Produced to %s key=%s", topic, key)


async def close_producer() -> None:
    global _producer
    if _producer is not None:
        await _producer.stop()
        _producer = None
        logger.info("Kafka producer stopped")
