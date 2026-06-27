from __future__ import annotations

import asyncio
import json
import logging
from abc import ABC, abstractmethod

from aiokafka import AIOKafkaConsumer

from app.core.settings import settings

logger = logging.getLogger(__name__)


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
        await consumer.start()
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
