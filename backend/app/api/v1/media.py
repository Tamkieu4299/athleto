from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import PresignRequest, PresignResponse, ProfileResponse, RegisterMediaRequest
from app.services.media_service import MediaService

router = APIRouter(prefix="/media", tags=["media"])
service = MediaService()


@router.post("/presign", response_model=PresignResponse)
def presign(payload: PresignRequest, current_user: dict = Depends(get_current_user)):
    return service.presign(current_user["user_id"], payload.filename, payload.content_type)


@router.post("/register", response_model=ProfileResponse)
def register_media(payload: RegisterMediaRequest, current_user: dict = Depends(get_current_user)):
    return service.register_asset(current_user["user_id"], payload.model_dump())
