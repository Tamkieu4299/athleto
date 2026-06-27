from __future__ import annotations

from dataclasses import dataclass

from app.core.settings import settings


@dataclass(frozen=True)
class DatabaseConfig:
    postgres_dsn: str
    mongo_dsn: str
    elasticsearch_url: str


def get_database_config() -> DatabaseConfig:
    return DatabaseConfig(
        postgres_dsn=settings.postgres_dsn,
        mongo_dsn=settings.mongo_dsn,
        elasticsearch_url=settings.elasticsearch_url,
    )

