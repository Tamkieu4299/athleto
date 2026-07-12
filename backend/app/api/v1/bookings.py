from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user, require_role
from app.api.v1.schemas import (
    AcceptedResponse,
    BookingCreateRequest,
    BookingResponse,
    BookingStatusUpdateRequest,
    CourtBookingCreateRequest,
)
from app.services.booking_service import BookingService

router = APIRouter(prefix="/bookings", tags=["bookings"])
service = BookingService()


@router.post("", response_model=AcceptedResponse, status_code=202)
async def create_booking(payload: BookingCreateRequest, current_user: dict = Depends(get_current_user)):
    data = payload.model_dump()
    return await service.create_booking(current_user["user_id"], data)


@router.get("", response_model=list[BookingResponse])
def list_bookings(current_user: dict = Depends(get_current_user)):
    return service.list_bookings()


@router.get("/court/{court_id}", response_model=list[BookingResponse])
def list_court_bookings(court_id: str, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.list_bookings_for_court(court_id)


@router.put("/{booking_id}/status", response_model=BookingResponse)
def update_booking_status(booking_id: str, payload: BookingStatusUpdateRequest, current_user: dict = Depends(require_role("admin", "court_manager", "venue_owner"))):
    return service.update_booking_status(booking_id, payload.status)
