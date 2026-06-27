from __future__ import annotations

from app.core.store import store
from app.core.persistence import persistence
from app.repositories.profile_repository import ProfileRepository
from app.repositories.user_repository import UserRepository


class ProfileService:
    def __init__(self):
        self.profiles = ProfileRepository()
        self.users = UserRepository()

    def me(self, user_id: str) -> dict:
        profile = next((profile for profile in self.profiles.list() if profile["user_id"] == user_id), None)
        if not profile:
            raise ValueError("Profile not found")
        persistence.mirror("profiles", profile["id"], profile)
        return profile

    def update(self, user_id: str, payload: dict) -> dict:
        profile = self.me(user_id)
        profile.update({k: v for k, v in payload.items() if v is not None})
        self.profiles.collection[profile["id"]] = profile
        persistence.mirror("profiles", profile["id"], profile)
        return profile

    def append_activity(self, user_id: str, activity: dict) -> dict:
        profile = self.me(user_id)
        profile.setdefault("missions", [])
        profile.setdefault("achievements", [])
        profile.setdefault("media_items", [])
        kind = activity.get("kind", "achievement")
        if kind == "mission":
            profile["missions"].append(activity)
        elif kind == "media":
            profile["media_items"].append(activity)
        elif kind == "review":
            profile.setdefault("review_history", []).append(activity)
        else:
            profile["achievements"].append(activity)
        self.profiles.collection[profile["id"]] = profile
        persistence.mirror("profiles", profile["id"], profile)
        return profile
