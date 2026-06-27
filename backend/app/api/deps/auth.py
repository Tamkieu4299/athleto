from __future__ import annotations

from fastapi import Header

from app.core.exceptions import UnauthorizedError
from app.core.security import decode_token


def get_current_user(authorization: str | None = Header(default=None)) -> dict:
    if not authorization or not authorization.startswith("Bearer "):
        raise UnauthorizedError()
    token = authorization.removeprefix("Bearer ").strip()
    claims = decode_token(token)
    return {"user_id": claims["sub"], "role": claims.get("role", "standard_user")}

