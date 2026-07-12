from __future__ import annotations

import asyncio
import json
import logging
from abc import ABC, abstractmethod

from aiokafka import AIOKafkaConsumer
from aiokafka.errors import KafkaConnectionError

from app.core.settings import settings

logger = logging.getLogger(__name__)

MAX_START_RETRIES = 10
START_RETRY_DELAY_SECONDS = 5


class BaseWorker(ABC):
    topic: str

    async def run(self) -> None:
        consumer = AIOKafkaConsumer(
            self.topic,
            bootstrap_servers=settings.kafka_bootstrap_servers,
            group_id=settings.kafka_consumer_group_id,
            auto_offset_reset="earliest",
            enable_auto_commit=False,
            value_deserializer=lambda b: json.loads(b.decode("utf-8")),
        )
        for attempt in range(1, MAX_START_RETRIES + 1):
            try:
                await consumer.start()
                break
            except KafkaConnectionError:
                if attempt == MAX_START_RETRIES:
                    logger.error("Kafka unavailable after %d attempts, giving up", MAX_START_RETRIES)
                    return
                logger.warning("Kafka not ready (attempt %d/%d), retrying in %ds...", attempt, MAX_START_RETRIES, START_RETRY_DELAY_SECONDS)
                await asyncio.sleep(START_RETRY_DELAY_SECONDS)

        logger.info("%s started, consuming from %s", self.__class__.__name__, self.topic)
        try:
            async for message in consumer:
                try:
                    await self.handle(message.value)
                    await consumer.commit()
                except Exception as exc:
                    logger.exception(
                        "%s handle error on partition %s offset %s — will retry: %s",
                        self.__class__.__name__, message.partition, message.offset, exc,
                    )
                    # Do NOT commit — message will be redelivered after the sleep
                    await asyncio.sleep(1)
        finally:
            await consumer.stop()
            logger.info("%s stopped", self.__class__.__name__)

    @abstractmethod
    async def handle(self, event: dict) -> None: ...
