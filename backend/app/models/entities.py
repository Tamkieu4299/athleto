from __future__ import annotations

from datetime import datetime
from enum import Enum
from typing import Any

from pydantic import BaseModel, Field


class UserRole(str, Enum):
    admin = "admin"
    standard_user = "standard_user"
    coach = "coach"
    venue_owner = "venue_owner"
    court_manager = "court_manager"


class ApprovalMode(str, Enum):
    auto_accept = "auto_accept"
    manual_verify = "manual_verify"


class JoinStatus(str, Enum):
    pending = "pending"
    accepted = "accepted"
    rejected = "rejected"


class BookingStatus(str, Enum):
    pending = "pending"
    confirmed = "confirmed"
    cancelled = "cancelled"


class SessionType(str, Enum):
    club = "club"
    match = "match"
    class_session = "class"


class User(BaseModel):
    id: str
    email: str
    phone_number: str | None = None
    password_hash: str
    role: UserRole = UserRole.standard_user
    status: str = "active"
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Profile(BaseModel):
    id: str
    user_id: str
    display_name: str
    bio: str | None = None
    avatar_url: str | None = None
    location: dict[str, Any] | None = None
    sports: list[str] = Field(default_factory=list)
    missions: list[dict[str, Any]] = Field(default_factory=list)
    achievements: list[dict[str, Any]] = Field(default_factory=list)
    media_items: list[dict[str, Any]] = Field(default_factory=list)
    review_history: list[dict[str, Any]] = Field(default_factory=list)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Session(BaseModel):
    id: str
    host_user_id: str
    workspace_type: SessionType
    context_id: str | None = None
    title: str
    sport_type: str
    skill_level: str
    location: dict[str, Any]
    starts_at: datetime
    ends_at: datetime
    capacity: int
    approval_mode: ApprovalMode
    status: str = "published"
    created_at: datetime = Field(default_factory=datetime.utcnow)


class SessionParticipant(BaseModel):
    id: str
    session_id: str
    user_id: str
    participant_role: str = "attendee"
    join_status: JoinStatus = JoinStatus.pending
    joined_at: datetime = Field(default_factory=datetime.utcnow)


class Venue(BaseModel):
    id: str
    owner_user_id: str
    name: str
    address: str
    location: dict[str, Any]
    contact_phone: str | None = None
    status: str = "active"
    description: str | None = None
    images: list[dict[str, Any]] = Field(default_factory=list)
    website: str | None = None


class Court(BaseModel):
    id: str
    venue_id: str
    name: str
    sport_type: str
    surface_type: str | None = None
    skill_level: str
    status: str = "open"
    location: dict[str, Any]
    description: str | None = None
    images: list[dict[str, Any]] = Field(default_factory=list)
    price_per_hour: float | None = None
    phone: str | None = None
    opening_hours: dict[str, Any] = Field(default_factory=dict)
    booking_slot_minutes: int = 60


class Booking(BaseModel):
    id: str
    court_id: str
    user_id: str
    start_time: datetime
    end_time: datetime
    status: BookingStatus = BookingStatus.pending
    created_at: datetime = Field(default_factory=datetime.utcnow)


class ChatThread(BaseModel):
    id: str
    session_id: str
    topic: str | None = None
    created_at: datetime = Field(default_factory=datetime.utcnow)


class ChatMessage(BaseModel):
    id: str
    thread_id: str
    user_id: str
    message_text: str
    media_url: str | None = None
    sent_at: datetime = Field(default_factory=datetime.utcnow)


class Review(BaseModel):
    id: str
    session_id: str
    reviewer_user_id: str
    reviewed_user_id: str
    rating: int = Field(ge=1, le=5)
    comment: str | None = None
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Workspace(BaseModel):
    id: str
    owner_user_id: str
    workspace_type: str = "coach"
    name: str
    description: str | None = None
    status: str = "active"
    created_at: datetime = Field(default_factory=datetime.utcnow)


class ClassPost(BaseModel):
    id: str
    workspace_id: str
    session_id: str
    title: str
    description: str | None = None


class VenueManager(BaseModel):
    id: str
    user_id: str
    venue_id: str
    role: str = "manager"
    granted_at: datetime = Field(default_factory=datetime.utcnow)


class CourtBlock(BaseModel):
    id: str
    court_id: str
    start_time: datetime
    end_time: datetime
    reason: str
    note: str | None = None
    created_by: str
    created_at: datetime = Field(default_factory=datetime.utcnow)


class CourtPost(BaseModel):
    id: str
    court_id: str
    author_user_id: str
    title: str
    body: str
    image_url: str | None = None
    published_at: datetime = Field(default_factory=datetime.utcnow)
    created_at: datetime = Field(default_factory=datetime.utcnow)


class CourtReview(BaseModel):
    id: str
    court_id: str
    user_id: str
    booking_id: str
    rating: int = Field(ge=1, le=5)
    comment: str | None = None
    created_at: datetime = Field(default_factory=datetime.utcnow)


class SessionPost(BaseModel):
    id: str
    session_id: str
    author_user_id: str
    title: str
    body: str
    image_url: str | None = None
    created_at: datetime = Field(default_factory=datetime.utcnow)


class SessionReview(BaseModel):
    id: str
    session_id: str
    reviewer_user_id: str
    reviewed_user_id: str
    rating: int = Field(ge=1, le=5)
    comment: str | None = None
    created_at: datetime = Field(default_factory=datetime.utcnow)


class Notification(BaseModel):
    id: str
    user_id: str
    type: str
    title: str
    body: str
    data: dict[str, Any] = Field(default_factory=dict)
    read: bool = False
    created_at: datetime = Field(default_factory=datetime.utcnow)

