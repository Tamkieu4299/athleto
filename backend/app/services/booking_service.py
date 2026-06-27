from __future__ import annotations

from datetime import datetime

from app.core.exceptions import ConflictError, NotFoundError
from app.core.persistence import persistence
from app.core.store import store
from app.models.entities import Booking, BookingStatus
from app.repositories.booking_repository import BookingRepository


class BookingService:
    def __init__(self):
        self.bookings = BookingRepository()

    def create_booking(self, user_id: str, payload: dict) -> dict:
        court_id = payload["court_id"]
        if court_id not in store.courts:
            raise NotFoundError("Court not found")
        start_time = self._parse_dt(payload["start_time"])
        end_time = self._parse_dt(payload["end_time"])
        for existing in self.bookings.list():
            if existing["court_id"] != court_id or existing["status"] == BookingStatus.cancelled.value:
                continue
            if not (end_time <= existing["start_time"] or start_time >= existing["end_time"]):
                raise ConflictError("Court already booked for the requested time")
        booking = Booking(
            id=store.next_id("booking"),
            court_id=court_id,
            user_id=user_id,
            start_time=start_time,
            end_time=end_time,
            status=BookingStatus.confirmed,
        )
        self.bookings.add(booking)
        persistence.mirror("bookings", booking.id, booking.model_dump())
        return booking.model_dump()

    def list_bookings(self) -> list[dict]:
        return self.bookings.list()

    def _parse_dt(self, value) -> datetime:
        if isinstance(value, datetime):
            return value
        return datetime.fromisoformat(str(value).replace("Z", "+00:00"))
