from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user, get_current_user_optional, require_role
from app.api.v1.schemas import (
    AvailabilityResponse,
    CourtBlockCreateRequest,
    CourtBlockResponse,
    CourtCreateRequest,
    CourtPostCreateRequest,
    CourtPostResponse,
    CourtResponse,
    CourtReviewCreateRequest,
    CourtReviewResponse,
    CourtReviewsListResponse,
    CourtUpdateRequest,
    ImageRegisterRequest,
)
from app.services.availability_service import AvailabilityService
from app.services.court_block_service import CourtBlockService
from app.services.court_post_service import CourtPostService
from app.services.court_service import CourtService
from app.services.review_service import ReviewService

router = APIRouter(prefix="/courts", tags=["courts"])
service = CourtService()
availability_service = AvailabilityService()
block_service = CourtBlockService()
post_service = CourtPostService()
review_service = ReviewService()


@router.post("", response_model=CourtResponse, status_code=201)
def create_court(payload: CourtCreateRequest, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return service.create_court(payload.venue_id, payload.model_dump(exclude={"venue_id"}))


@router.get("", response_model=list[CourtResponse])
def list_courts(current_user: dict | None = Depends(get_current_user_optional)):
    return service.list_courts()


@router.get("/{court_id}", response_model=CourtResponse)
def get_court(court_id: str, current_user: dict | None = Depends(get_current_user_optional)):
    return service.get_court(court_id)


@router.put("/{court_id}", response_model=CourtResponse)
def update_court(court_id: str, payload: CourtUpdateRequest, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return service.update_court(court_id, current_user["user_id"], payload.model_dump(exclude_none=True))


@router.delete("/{court_id}", response_model=CourtResponse)
def delete_court(court_id: str, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return service.delete_court(court_id, current_user["user_id"])


@router.get("/{court_id}/availability", response_model=AvailabilityResponse)
def get_availability(court_id: str, date: str, current_user: dict = Depends(get_current_user)):
    return availability_service.get_availability(court_id, date)


@router.post("/{court_id}/blocks", response_model=CourtBlockResponse, status_code=201)
def create_block(court_id: str, payload: CourtBlockCreateRequest, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return block_service.create_block(court_id, current_user["user_id"], payload.model_dump())


@router.get("/{court_id}/blocks", response_model=list[CourtBlockResponse])
def list_blocks(court_id: str, current_user: dict = Depends(get_current_user)):
    return block_service.list_blocks(court_id)


@router.delete("/{court_id}/blocks/{block_id}")
def delete_block(court_id: str, block_id: str, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    block_service.delete_block(court_id, block_id, current_user["user_id"])
    return {"ok": True}


@router.post("/{court_id}/posts", response_model=CourtPostResponse, status_code=201)
def create_post(court_id: str, payload: CourtPostCreateRequest, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return post_service.create_post(court_id, current_user["user_id"], payload.model_dump())


@router.get("/{court_id}/posts", response_model=list[CourtPostResponse])
def list_posts(court_id: str, current_user: dict | None = Depends(get_current_user_optional)):
    return post_service.list_posts(court_id)


@router.post("/{court_id}/images", response_model=CourtResponse)
def add_court_image(court_id: str, payload: ImageRegisterRequest, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return service.add_image(court_id, current_user["user_id"], payload.model_dump())


@router.delete("/{court_id}/images/{asset_id}", response_model=CourtResponse)
def delete_court_image(court_id: str, asset_id: str, current_user: dict = Depends(require_role("admin", "venue_owner", "court_manager"))):
    return service.remove_image(court_id, current_user["user_id"], asset_id)


@router.post("/{court_id}/reviews", response_model=CourtReviewResponse, status_code=201)
def create_court_review(court_id: str, payload: CourtReviewCreateRequest, current_user: dict = Depends(get_current_user)):
    return review_service.create_court_review(
        court_id=court_id,
        user_id=current_user["user_id"],
        booking_id=payload.booking_id,
        rating=payload.rating,
        comment=payload.comment,
    )


@router.get("/{court_id}/reviews", response_model=CourtReviewsListResponse)
def list_court_reviews(court_id: str, current_user: dict | None = Depends(get_current_user_optional)):
    return review_service.list_court_reviews(court_id)
