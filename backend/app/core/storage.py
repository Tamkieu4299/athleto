from __future__ import annotations

import logging
from uuid import uuid4

import boto3
from botocore.config import Config

from app.core.settings import settings

logger = logging.getLogger(__name__)


def _get_s3_client():
    return boto3.client(
        "s3",
        endpoint_url=settings.s3_endpoint_url or None,
        aws_access_key_id=settings.s3_access_key,
        aws_secret_access_key=settings.s3_secret_key,
        region_name=settings.s3_region,
        config=Config(signature_version="s3v4"),
    )


def ensure_bucket() -> None:
    """Create the S3 bucket if it doesn't exist (idempotent)."""
    if not settings.s3_access_key:
        return
    try:
        client = _get_s3_client()
        existing = [b["Name"] for b in client.list_buckets().get("Buckets", [])]
        if settings.s3_bucket not in existing:
            client.create_bucket(
                Bucket=settings.s3_bucket,
                CreateBucketConfiguration={"LocationConstraint": settings.s3_region}
                if settings.s3_region != "us-east-1"
                else {},
            )
            logger.info("Created S3 bucket: %s", settings.s3_bucket)
    except Exception:
        logger.warning("Could not ensure S3 bucket exists — uploads will fail")


def generate_presigned_upload(filename: str, content_type: str) -> dict:
    """Generate a presigned PUT URL for direct client upload to S3/MinIO."""
    if not settings.s3_access_key:
        raise NotImplementedError("Object storage not configured — set S3_ACCESS_KEY")

    asset_id = str(uuid4())
    safe_name = filename.replace(" ", "_").replace("/", "_")
    key = f"uploads/{asset_id}/{safe_name}"

    client = _get_s3_client()
    upload_url = client.generate_presigned_url(
        "put_object",
        Params={
            "Bucket": settings.s3_bucket,
            "Key": key,
            "ContentType": content_type,
        },
        ExpiresIn=3600,
    )

    base = settings.s3_public_url.rstrip("/")
    asset_url = f"{base}/{settings.s3_bucket}/{key}"

    return {
        "asset_id": asset_id,
        "upload_url": upload_url,
        "asset_url": asset_url,
        "content_type": content_type,
    }


def generate_presigned_get(key: str, expires_in: int = 3600) -> str:
    """Generate a presigned GET URL for reading an object."""
    if not settings.s3_access_key:
        raise NotImplementedError("Object storage not configured")

    client = _get_s3_client()
    return client.generate_presigned_url(
        "get_object",
        Params={"Bucket": settings.s3_bucket, "Key": key},
        ExpiresIn=expires_in,
    )


def delete_object(key: str) -> None:
    """Delete an object from S3/MinIO."""
    if not settings.s3_access_key:
        return
    client = _get_s3_client()
    client.delete_object(Bucket=settings.s3_bucket, Key=key)
