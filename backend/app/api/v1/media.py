from __future__ import annotations

import shutil
from pathlib import Path
from uuid import uuid4

from fastapi import APIRouter, Depends, UploadFile

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import PresignRequest, PresignResponse, RegisterMediaRequest
from app.services.media_service import MediaService

router = APIRouter(prefix="/media", tags=["media"])
service = MediaService()

UPLOAD_DIR = Path("uploads/media")


@router.post("/presign", response_model=PresignResponse)
def presign(payload: PresignRequest, current_user: dict = Depends(get_current_user)):
    return service.presign(current_user["user_id"], payload.filename, payload.content_type)


@router.post("/upload")
def upload_file(file: UploadFile, current_user: dict = Depends(get_current_user)):
    asset_id = str(uuid4())
    UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
    suffix = Path(file.filename or "file").suffix or ".bin"
    dest = UPLOAD_DIR / f"{asset_id}{suffix}"
    with open(dest, "wb") as f:
        shutil.copyfileobj(file.file, f)
    return {
        "asset_id": asset_id,
        "url": f"/uploads/media/{asset_id}{suffix}",
        "filename": file.filename,
        "content_type": file.content_type,
    }


@router.post("/register")
def register_media(payload: RegisterMediaRequest, current_user: dict = Depends(get_current_user)):
    return service.register_asset(current_user["user_id"], payload.model_dump())
