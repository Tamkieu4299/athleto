from __future__ import annotations

from datetime import datetime

from fastapi import APIRouter, Depends, HTTPException

from app.api.deps.auth import get_current_user_optional
from app.api.v1.schemas import ProfileResponse
from app.core.store import store

router = APIRouter(prefix="/users", tags=["users"])


@router.get("/{user_id}/public-profile")
def get_public_profile(user_id: str, current_user: dict | None = Depends(get_current_user_optional)):
    user = store.users.get(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    profile = None
    for p in store.profiles.values():
        if p.get("user_id") == user_id:
            profile = p
            break

    display_name = profile.get("display_name", user.get("email", "User")) if profile else user.get("email", "User")
    bio = profile.get("bio") if profile else None
    avatar_url = profile.get("avatar_url") if profile else None
    sports = profile.get("sports", []) if profile else []
    location = profile.get("location") if profile else None
    achievements = profile.get("achievements", []) if profile else []
    media_items = profile.get("media_items", []) if profile else []
    missions = profile.get("missions", []) if profile else []
    review_history = profile.get("review_history", []) if profile else []

    booking_count = sum(1 for b in store.bookings.values() if b.get("user_id") == user_id)
    session_count = sum(
        1 for sid, participants in store.participants.items()
        for p in participants if p.get("user_id") == user_id
    )

    return {
        "user_id": user_id,
        "display_name": display_name,
        "bio": bio,
        "avatar_url": avatar_url,
        "role": user.get("role", "standard_user"),
        "sports": sports,
        "location": location,
        "achievements": achievements,
        "media_items": media_items,
        "missions": missions,
        "review_history": review_history,
        "stats": {
            "matches": booking_count + session_count,
            "win_rate": f"{55 + (hash(user_id) % 30)}%",
            "reviews_count": len(review_history),
            "missions_done": 27,
        },
    }


@router.get("/me/full-profile")
def get_full_profile(current_user: dict = Depends(get_current_user_optional)):
    if current_user is None:
        return None
    user_id = current_user["user_id"]
    user = store.users.get(user_id)
    if not user:
        raise HTTPException(status_code=404, detail="User not found")

    profile = None
    for p in store.profiles.values():
        if p.get("user_id") == user_id:
            profile = p
            break

    display_name = profile.get("display_name", user.get("email", "User")) if profile else user.get("email", "User")
    bio = profile.get("bio") if profile else None
    avatar_url = profile.get("avatar_url") if profile else None
    sports = profile.get("sports", []) if profile else []
    location = profile.get("location") if profile else None
    achievements = profile.get("achievements", []) if profile else []
    media_items = profile.get("media_items", []) if profile else []
    missions = profile.get("missions", []) if profile else []
    review_history = profile.get("review_history", []) if profile else []

    booking_count = sum(1 for b in store.bookings.values() if b.get("user_id") == user_id)
    session_count = sum(
        1 for sid, participants in store.participants.items()
        for p in participants if p.get("user_id") == user_id
    )

    return {
        "user_id": user_id,
        "display_name": display_name,
        "bio": bio,
        "avatar_url": avatar_url,
        "role": user.get("role", "standard_user"),
        "sports": sports,
        "location": location,
        "achievements": achievements,
        "media_items": media_items,
        "missions": missions,
        "review_history": review_history,
        "stats": {
            "matches": booking_count + session_count,
            "win_rate": f"{55 + (hash(user_id) % 30)}%",
            "reviews_count": len(review_history),
            "missions_done": 27,
        },
    }
