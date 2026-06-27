from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import AcceptedResponse, BookingCreateRequest, BookingResponse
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
