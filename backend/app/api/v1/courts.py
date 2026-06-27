from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import CourtCreateRequest, CourtResponse
from app.services.court_service import CourtService

router = APIRouter(prefix="/courts", tags=["courts"])
service = CourtService()


@router.post("", response_model=CourtResponse)
def create_court(payload: CourtCreateRequest, current_user: dict = Depends(get_current_user)):
    return service.create_court(payload.venue_id, payload.model_dump(exclude={"venue_id"}))


@router.get("", response_model=list[CourtResponse])
def list_courts(current_user: dict = Depends(get_current_user)):
    return service.list_courts()
