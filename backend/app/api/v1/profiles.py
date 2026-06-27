from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import ProfileResponse, ProfileUpdateRequest
from app.services.profile_service import ProfileService

router = APIRouter(prefix="/profile", tags=["profile"])
service = ProfileService()


@router.get("/me", response_model=ProfileResponse)
def me(current_user: dict = Depends(get_current_user)):
    return service.me(current_user["user_id"])


@router.patch("/me", response_model=ProfileResponse)
def update_profile(payload: ProfileUpdateRequest, current_user: dict = Depends(get_current_user)):
    return service.update(current_user["user_id"], payload.model_dump(exclude_none=True))
