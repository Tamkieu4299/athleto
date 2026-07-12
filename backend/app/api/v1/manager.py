from fastapi import APIRouter, Depends

from app.api.deps.auth import require_role
from app.api.v1.schemas import ManagerStatsResponse, VenueResponse
from app.services.venue_service import VenueService

router = APIRouter(prefix="/manager", tags=["manager"])
service = VenueService()


@router.get("/venues", response_model=list[VenueResponse])
def list_managed_venues(current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.list_manager_venues(current_user["user_id"])


@router.get("/stats", response_model=ManagerStatsResponse)
def get_manager_stats(current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.get_manager_stats(current_user["user_id"])
