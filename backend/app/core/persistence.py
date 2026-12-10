from __future__ import annotations

from dataclasses import dataclass
from typing import Any
import json
import logging

from app.core.settings import settings
from app.core.store import store

logger = logging.getLogger(__name__)

try:  # optional dependency
    import psycopg  # type: ignore
except Exception:  # pragma: no cover - optional
    psycopg = None

try:  # optional dependency
    from pymongo import MongoClient  # type: ignore
except Exception:  # pragma: no cover - optional
    MongoClient = None

try:  # optional dependency
    from elasticsearch import Elasticsearch  # type: ignore
except Exception:  # pragma: no cover - optional
    Elasticsearch = None


@dataclass
class PersistenceTargets:
    postgres_enabled: bool = False
    mongo_enabled: bool = False
    elastic_enabled: bool = False


class PersistenceGateway:
    def __init__(self) -> None:
        self.targets = PersistenceTargets()
        if settings.light_stack:
            self._postgres = None
            self._mongo = None
            self._elastic = None
            return
        self._postgres = self._connect_postgres()
        self._mongo = self._connect_mongo()
        self._elastic = self._connect_elastic()

    def _connect_postgres(self):
        if psycopg is None:
            return None
        try:
            conn = psycopg.connect(settings.postgres_dsn)  # type: ignore[attr-defined]
            conn.autocommit = True
            self.targets.postgres_enabled = True
            self._ensure_postgres_shadow_table(conn)
            return conn
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("PostgreSQL disabled: %s", exc)
            return None

    def _ensure_postgres_shadow_table(self, conn) -> None:
        sql = """
        CREATE TABLE IF NOT EXISTS records (
            entity_type TEXT NOT NULL,
            entity_id TEXT NOT NULL,
            payload JSONB NOT NULL,
            updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
            PRIMARY KEY (entity_type, entity_id)
        );
        """
        with conn.cursor() as cur:
            cur.execute(sql)

    def _connect_mongo(self):
        if MongoClient is None:
            return None
        try:
            client = MongoClient(settings.mongo_dsn)
            self.targets.mongo_enabled = True
            return client
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("MongoDB disabled: %s", exc)
            return None

    def _connect_elastic(self):
        if Elasticsearch is None:
            return None
        try:
            client = Elasticsearch(settings.elasticsearch_url)
            self.targets.elastic_enabled = True
            return client
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("Elasticsearch disabled: %s", exc)
            return None

    def mirror(self, entity_type: str, entity_id: str, payload: dict[str, Any]) -> None:
        self._mirror_postgres(entity_type, entity_id, payload)
        self._mirror_mongo(entity_type, entity_id, payload)

    def index(self, index_name: str, document: dict[str, Any]) -> None:
        if self._elastic is None:
            store.search_index[index_name].append(document)
            return
        try:
            self._elastic.index(index=index_name, id=document.get("id"), document=document)
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("Elasticsearch index fallback: %s", exc)
            store.search_index[index_name].append(document)

    def search(
        self,
        index_name: str,
        lat: float,
        lon: float,
        radius_km: float,
        sport: str | None,
        level: str | None,
    ) -> list[dict[str, Any]]:
        if self._elastic is None:
            return []
        try:
            must: list[dict[str, Any]] = [
                {"geo_distance": {"distance": f"{radius_km}km", "location": {"lat": lat, "lon": lon}}}
            ]
            if sport:
                must.append({"match": {"sport_type": sport}})
            if level:
                must.append({"term": {"skill_level": level}})
            response = self._elastic.search(index=index_name, query={"bool": {"must": must}})
            hits = response.get("hits", {}).get("hits", [])
            return [hit.get("_source", {}) | {"distance_km": None} for hit in hits]
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("Elasticsearch search fallback: %s", exc)
            return []

    def _mirror_postgres(self, entity_type: str, entity_id: str, payload: dict[str, Any]) -> None:
        if self._postgres is None:
            return
        try:
            with self._postgres.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO records (entity_type, entity_id, payload, updated_at)
                    VALUES (%s, %s, %s::jsonb, NOW())
                    ON CONFLICT (entity_type, entity_id)
                    DO UPDATE SET payload = EXCLUDED.payload, updated_at = NOW()
                    """,
                    (entity_type, entity_id, json.dumps(payload)),
                )
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("PostgreSQL mirror fallback: %s", exc)

    def _mirror_mongo(self, entity_type: str, entity_id: str, payload: dict[str, Any]) -> None:
        if self._mongo is None:
            return
        try:
            db = self._mongo["sports_social"]
            collection = db[entity_type]
            collection.update_one({"_id": entity_id}, {"$set": payload | {"_id": entity_id}}, upsert=True)
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("MongoDB mirror fallback: %s", exc)

    def fetch_records(self, entity_type: str) -> list[dict[str, Any]]:
        if self._postgres is None:
            return []
        try:
            with self._postgres.cursor() as cur:
                cur.execute(
                    "SELECT entity_id, payload FROM records WHERE entity_type = %s ORDER BY updated_at ASC",
                    (entity_type,),
                )
                rows = cur.fetchall()
            return [row[1] | {"id": row[0]} for row in rows]
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("PostgreSQL fetch fallback: %s", exc)
            return []

    def fetch_record(self, entity_type: str, entity_id: str) -> dict[str, Any] | None:
        if self._postgres is None:
            return None
        try:
            with self._postgres.cursor() as cur:
                cur.execute(
                    "SELECT entity_id, payload FROM records WHERE entity_type = %s AND entity_id = %s",
                    (entity_type, entity_id),
                )
                row = cur.fetchone()
            if row is None:
                return None
            return row[1] | {"id": row[0]}
        except Exception as exc:  # pragma: no cover - optional runtime path
            logger.info("PostgreSQL fetch-by-id fallback: %s", exc)
            return None


persistence = PersistenceGateway()
