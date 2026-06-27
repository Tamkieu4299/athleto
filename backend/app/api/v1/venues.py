from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import VenueCreateRequest, VenueResponse
from app.services.venue_service import VenueService

router = APIRouter(prefix="/venues", tags=["venues"])
service = VenueService()


@router.post("", response_model=VenueResponse)
def create_venue(payload: VenueCreateRequest, current_user: dict = Depends(get_current_user)):
    return service.create_venue(current_user["user_id"], payload.model_dump())


@router.get("", response_model=list[VenueResponse])
def list_venues(current_user: dict = Depends(get_current_user)):
    return service.list_venues()
