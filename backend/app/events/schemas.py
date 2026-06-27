from __future__ import annotations

import uuid
from datetime import datetime, timezone
from typing import Literal

from pydantic import BaseModel, Field


def _now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


def _uuid() -> str:
    return str(uuid.uuid4())


class UserJoinRequestedEvent(BaseModel):
    event_type: Literal["UserJoinRequested"] = "UserJoinRequested"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    session_id: str
    user_id: str
    approval_mode: str
    occurred_at: str = Field(default_factory=_now_iso)


class VenueBookRequestedEvent(BaseModel):
    event_type: Literal["VenueBookRequested"] = "VenueBookRequested"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    court_id: str
    venue_id: str
    user_id: str
    start_time: str
    end_time: str
    date_slot: str
    time_slot: str
    lock_key: str
    occurred_at: str = Field(default_factory=_now_iso)


class MatchRegistrationConfirmedEvent(BaseModel):
    event_type: Literal["MatchRegistrationConfirmed"] = "MatchRegistrationConfirmed"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    session_id: str
    participant_id: str
    user_id: str
    join_status: str
    occurred_at: str = Field(default_factory=_now_iso)


class VenueBookingConfirmedEvent(BaseModel):
    event_type: Literal["VenueBookingConfirmed"] = "VenueBookingConfirmed"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    booking_id: str
    court_id: str
    user_id: str
    start_time: str
    end_time: str
    occurred_at: str = Field(default_factory=_now_iso)


class MatchRegistrationFailedEvent(BaseModel):
    event_type: Literal["MatchRegistrationFailed"] = "MatchRegistrationFailed"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    session_id: str
    user_id: str
    reason: str
    occurred_at: str = Field(default_factory=_now_iso)


class VenueBookingFailedEvent(BaseModel):
    event_type: Literal["VenueBookingFailed"] = "VenueBookingFailed"
    event_id: str = Field(default_factory=_uuid)
    tracking_id: str
    court_id: str
    user_id: str
    reason: str
    occurred_at: str = Field(default_factory=_now_iso)
