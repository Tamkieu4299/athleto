from __future__ import annotations

from datetime import datetime
from enum import Enum
from typing import Any

from pydantic import BaseModel, Field


class SessionWorkspaceType(str, Enum):
    club = "club"
    match = "match"
    class_session = "class"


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


class Role(str, Enum):
    admin = "admin"
    standard_user = "standard_user"
    coach = "coach"
    venue_owner = "venue_owner"


class RegisterRequest(BaseModel):
    email: str
    password: str
    phone_number: str | None = None
    display_name: str


class LoginRequest(BaseModel):
    email: str
    password: str


class AuthResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: dict[str, Any] | None = None
    profile: dict[str, Any] | None = None


class ProfileUpdateRequest(BaseModel):
    display_name: str | None = None
    bio: str | None = None
    avatar_url: str | None = None
    sports: list[str] | None = None
    location: dict[str, Any] | None = None


class ProfileResponse(BaseModel):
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
    created_at: datetime


class PresignRequest(BaseModel):
    filename: str
    content_type: str


class PresignResponse(BaseModel):
    asset_id: str
    upload_url: str
    asset_url: str
    content_type: str


class RegisterMediaRequest(BaseModel):
    asset_url: str
    filename: str
    content_type: str
    title: str | None = None


class SessionCreateRequest(BaseModel):
    workspace_type: SessionWorkspaceType
    context_id: str | None = None
    title: str
    sport_type: str
    skill_level: str
    location: dict[str, Any]
    starts_at: datetime
    ends_at: datetime
    capacity: int
    approval_mode: ApprovalMode


class SessionParticipantResponse(BaseModel):
    id: str
    session_id: str
    user_id: str
    participant_role: str
    join_status: JoinStatus


class SendMessageRequest(BaseModel):
    message_text: str
    media_url: str | None = None


class ChatMessageResponse(BaseModel):
    id: str
    user_id: str
    message_text: str
    media_url: str | None = None


class ChatThreadResponse(BaseModel):
    id: str
    session_id: str
    messages: list[ChatMessageResponse]


class SessionResponse(BaseModel):
    id: str
    host_user_id: str
    workspace_type: SessionWorkspaceType
    context_id: str | None = None
    title: str
    sport_type: str
    skill_level: str
    location: dict[str, Any]
    starts_at: datetime
    ends_at: datetime
    capacity: int
    approval_mode: ApprovalMode
    status: str
    participants: list[SessionParticipantResponse] = Field(default_factory=list)
    chat: ChatThreadResponse | None = None


class JoinResponse(BaseModel):
    id: str
    session_id: str
    user_id: str
    participant_role: str
    join_status: JoinStatus


class SearchRequest(BaseModel):
    lat: float
    lon: float
    radius_km: float = 10
    sport: str | None = None
    level: str | None = None


class SearchResult(BaseModel):
    id: str
    entity_type: str | None = None
    title: str | None = None
    sport_type: str | None = None
    skill_level: str | None = None
    location: dict[str, Any] | None = None
    description: str | None = None
    distance_km: float | None = None


class VenueCreateRequest(BaseModel):
    name: str
    address: str
    location: dict[str, Any]
    contact_phone: str | None = None


class VenueResponse(BaseModel):
    id: str
    owner_user_id: str
    name: str
    address: str
    location: dict[str, Any]
    contact_phone: str | None = None
    status: str


class CourtCreateRequest(BaseModel):
    venue_id: str
    name: str
    sport_type: str
    surface_type: str | None = None
    skill_level: str
    location: dict[str, Any]


class CourtResponse(BaseModel):
    id: str
    venue_id: str
    name: str
    sport_type: str
    surface_type: str | None = None
    skill_level: str
    status: str
    location: dict[str, Any]


class BookingCreateRequest(BaseModel):
    court_id: str
    start_time: datetime
    end_time: datetime


class BookingResponse(BaseModel):
    id: str
    court_id: str
    user_id: str
    start_time: datetime
    end_time: datetime
    status: BookingStatus
    created_at: datetime


class WorkspaceCreateRequest(BaseModel):
    workspace_type: str = "coach"
    name: str
    description: str | None = None


class WorkspaceResponse(BaseModel):
    id: str
    owner_user_id: str
    workspace_type: str
    name: str
    description: str | None = None
    status: str
    created_at: datetime


class ClassCreateRequest(BaseModel):
    workspace_id: str
    title: str
    description: str | None = None
    sport_type: str
    skill_level: str
    location: dict[str, Any]
    starts_at: datetime
    ends_at: datetime
    capacity: int
    approval_mode: ApprovalMode = ApprovalMode.manual_verify


class DashboardMetric(BaseModel):
    label: str
    value: str
    tone: str


class DashboardAvailabilityRow(BaseModel):
    court: str
    slots: list[str]


class DashboardVenueSummary(BaseModel):
    name: str
    courts: int
    occupancy: str
    next: str


class DashboardApprovalItem(BaseModel):
    name: str
    user: str
    status: str
    note: str
    color: str


class DashboardClassItem(BaseModel):
    title: str
    time: str
    coach: str
    seats: str


class DashboardWorkspaceNode(BaseModel):
    label: str
    tone: str
    children: list[str]


class DashboardFeedItem(BaseModel):
    type: str
    title: str
    subtitle: str


class DashboardAgendaItem(BaseModel):
    time: str
    label: str
    tone: str


class DashboardSummary(BaseModel):
    metrics: list[DashboardMetric]
    court_availability: list[DashboardAvailabilityRow]
    venues: list[DashboardVenueSummary]
    approvals: list[DashboardApprovalItem]
    classes: list[DashboardClassItem]
    workspace_tree: list[DashboardWorkspaceNode]
    feed_items: list[DashboardFeedItem]
    agenda: list[DashboardAgendaItem]


class ClassResponse(BaseModel):
    id: str
    workspace_id: str
    session_id: str
    title: str
    description: str | None = None
    session: SessionResponse | None = None


class ReviewCreateRequest(BaseModel):
    session_id: str
    reviewer_user_id: str
    reviewed_user_id: str
    rating: int = Field(ge=1, le=5)
    comment: str | None = None


class ReviewResponse(BaseModel):
    id: str
    session_id: str
    reviewer_user_id: str
    reviewed_user_id: str
    rating: int
    comment: str | None = None


class AcceptedResponse(BaseModel):
    tracking_id: str
    status: str = "pending"
    polling_url: str


class TransactionStatusResponse(BaseModel):
    tracking_id: str
    event_type: str
    aggregate_id: str
    user_id: str
    status: str
    failure_reason: str | None = None
    created_at: str
    updated_at: str
