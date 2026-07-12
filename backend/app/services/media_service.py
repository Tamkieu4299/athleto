from __future__ import annotations

import logging
from uuid import uuid4

from app.core.persistence import persistence
from app.core.storage import generate_presigned_upload
from app.services.profile_service import ProfileService

logger = logging.getLogger(__name__)


class MediaService:
    def __init__(self):
        self.profiles = ProfileService()

    def presign(self, user_id: str, filename: str, content_type: str) -> dict:
        return generate_presigned_upload(filename, content_type)

    def register_asset(self, user_id: str, asset: dict) -> dict:
        profile = self.profiles.append_activity(user_id, {"kind": "media", **asset})
        persistence.mirror("profiles", profile["id"], profile)
        return profile
