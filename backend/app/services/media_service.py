from __future__ import annotations

from uuid import uuid4

from app.core.persistence import persistence
from app.services.profile_service import ProfileService


class MediaService:
    def __init__(self):
        self.profiles = ProfileService()

    def presign(self, user_id: str, filename: str, content_type: str) -> dict:
        asset_id = str(uuid4())
        return {
            "asset_id": asset_id,
            "upload_url": f"https://storage.example.com/uploads/{asset_id}/{filename}",
            "asset_url": f"https://storage.example.com/assets/{asset_id}",
            "content_type": content_type,
        }

    def register_asset(self, user_id: str, asset: dict) -> dict:
        profile = self.profiles.append_activity(user_id, {"kind": "media", **asset})
        persistence.mirror("profiles", profile["id"], profile)
        return profile
