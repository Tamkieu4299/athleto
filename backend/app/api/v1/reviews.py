from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import (
    ReviewCreateRequest,
    ReviewResponse,
)
from app.services.review_service import ReviewService

router = APIRouter(prefix="/reviews", tags=["reviews"])
service = ReviewService()


@router.post("", response_model=ReviewResponse)
def create_review(payload: ReviewCreateRequest, current_user: dict = Depends(get_current_user)):
    data = payload.model_dump()
    data["reviewer_user_id"] = current_user["user_id"]
    return service.create_review(**data)


@router.get("", response_model=list[ReviewResponse])
def list_reviews(session_id: str | None = None, current_user: dict = Depends(get_current_user)):
    return service.list_reviews(session_id)


@router.get("/me")
def list_my_reviews(current_user: dict = Depends(get_current_user)):
    return service.list_user_reviews(current_user["user_id"])
