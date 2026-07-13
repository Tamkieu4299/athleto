from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user, get_current_user_optional, require_role
from app.api.v1.schemas import ImageRegisterRequest, VenueCreateRequest, VenueResponse, VenueUpdateRequest
from app.services.venue_service import VenueService

router = APIRouter(prefix="/venues", tags=["venues"])
service = VenueService()


@router.post("", response_model=VenueResponse, status_code=201)
def create_venue(payload: VenueCreateRequest, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.create_venue(current_user["user_id"], payload.model_dump(exclude_none=True))


@router.get("", response_model=list[VenueResponse])
def list_venues(current_user: dict = Depends(get_current_user)):
    return service.list_venues()


@router.get("/{venue_id}", response_model=VenueResponse)
def get_venue(venue_id: str, current_user: dict = Depends(get_current_user_optional)):
    return service.get_venue(venue_id)


@router.put("/{venue_id}", response_model=VenueResponse)
def update_venue(venue_id: str, payload: VenueUpdateRequest, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.update_venue(venue_id, current_user["user_id"], payload.model_dump(exclude_none=True))


@router.post("/{venue_id}/images", response_model=VenueResponse)
def add_venue_image(venue_id: str, payload: ImageRegisterRequest, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.add_image(venue_id, current_user["user_id"], payload.model_dump())


@router.delete("/{venue_id}/images/{asset_id}", response_model=VenueResponse)
def delete_venue_image(venue_id: str, asset_id: str, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.remove_image(venue_id, current_user["user_id"], asset_id)
