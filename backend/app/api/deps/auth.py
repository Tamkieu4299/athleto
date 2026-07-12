from __future__ import annotations

from functools import wraps
from typing import Callable

from fastapi import Header

from app.core.exceptions import ForbiddenError, UnauthorizedError
from app.core.security import decode_token


def get_current_user(authorization: str | None = Header(default=None)) -> dict:
    if not authorization or not authorization.startswith("Bearer "):
        raise UnauthorizedError()
    token = authorization.removeprefix("Bearer ").strip()
    claims = decode_token(token)
    return {"user_id": claims["sub"], "role": claims.get("role", "standard_user")}


def get_current_user_optional(authorization: str | None = Header(default=None)) -> dict | None:
    if not authorization or not authorization.startswith("Bearer "):
        return None
    token = authorization.removeprefix("Bearer ").strip()
    try:
        claims = decode_token(token)
        return {"user_id": claims["sub"], "role": claims.get("role", "standard_user")}
    except Exception:
        return None


def require_role(*allowed_roles: str) -> Callable:
    def dependency(authorization: str | None = Header(default=None)) -> dict:
        if not authorization or not authorization.startswith("Bearer "):
            raise UnauthorizedError()
        token = authorization.removeprefix("Bearer ").strip()
        claims = decode_token(token)
        role = claims.get("role", "standard_user")
        if role not in allowed_roles:
            raise ForbiddenError(f"Requires role: {', '.join(allowed_roles)}")
        return {"user_id": claims["sub"], "role": role}
    return dependency
