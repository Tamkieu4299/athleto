from __future__ import annotations

import bcrypt

from app.core.exceptions import ConflictError, UnauthorizedError
from app.core.security import create_access_token
from app.core.settings import settings
from app.core.store import store
from app.core.persistence import persistence
from app.models.entities import User, UserRole
from app.repositories.profile_repository import ProfileRepository
from app.repositories.user_repository import UserRepository


class AuthService:
    def __init__(self):
        self.users = UserRepository()
        self.profiles = ProfileRepository()

    def register(self, email: str, password: str, phone_number: str | None, display_name: str, role: str | None = None) -> dict:
        existing = next((user for user in self.users.list() if user["email"] == email), None)
        if existing:
            raise ConflictError("A user with this email already exists")

        user_role = UserRole.standard_user
        if role:
            try:
                user_role = UserRole(role)
            except ValueError:
                pass

        user = User(
            id=store.next_id("user"),
            email=email,
            phone_number=phone_number,
            password_hash=self._hash_password(password),
            role=user_role,
        )
        profile = {
            "id": store.next_id("profile"),
            "user_id": user.id,
            "display_name": display_name,
            "bio": None,
            "avatar_url": None,
            "location": None,
            "sports": [],
            "missions": [],
            "achievements": [],
            "media_items": [],
            "review_history": [],
            "created_at": user.created_at,
        }
        self.users.add(user)
        self.profiles.collection[profile["id"]] = profile
        persistence.mirror("profiles", profile["id"], profile)
        return {
            "access_token": create_access_token(user.id, user.role.value),
            "token_type": "bearer",
            "user": user.model_dump(),
            "profile": profile,
        }

    def login(self, email: str, password: str) -> dict:
        user = next((u for u in self.users.list() if u["email"] == email), None)
        if not user:
            raise UnauthorizedError("Invalid credentials")
        if not self._verify_password(password, user["password_hash"]):
            raise UnauthorizedError("Invalid credentials")
        role = user["role"].value if hasattr(user["role"], "value") else str(user["role"])
        profile = next((profile for profile in self.profiles.list() if profile["user_id"] == user["id"]), None)
        return {
            "access_token": create_access_token(user["id"], role),
            "token_type": "bearer",
            "user": user,
            "profile": profile,
        }

    def seed_admin(self) -> None:
        existing = next((user for user in self.users.list() if user["email"] == settings.admin_email), None)
        if existing:
            return
        user = User(
            id=store.next_id("user"),
            email=settings.admin_email,
            phone_number=None,
            password_hash=self._hash_password(settings.admin_password),
            role=UserRole.admin,
        )
        profile = {
            "id": store.next_id("profile"),
            "user_id": user.id,
            "display_name": settings.admin_display_name,
            "bio": "System administrator",
            "avatar_url": None,
            "location": None,
            "sports": [],
            "missions": [],
            "achievements": [],
            "media_items": [],
            "review_history": [],
            "created_at": user.created_at,
        }
        self.users.add(user)
        self.profiles.collection[profile["id"]] = profile
        persistence.mirror("profiles", profile["id"], profile)

    def _hash_password(self, password: str) -> str:
        return bcrypt.hashpw(password.encode("utf-8"), bcrypt.gensalt()).decode("utf-8")

    def _verify_password(self, password: str, password_hash: str) -> bool:
        return bcrypt.checkpw(password.encode("utf-8"), password_hash.encode("utf-8"))
