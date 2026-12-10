from __future__ import annotations

from pydantic import BaseModel, Field


class ClubSummary(BaseModel):
    display_name: str


class SeasonListItem(BaseModel):
    id: str
    name: str
    status: str
    is_open: bool


class GroupPublic(BaseModel):
    id: str
    name: str
    short_code: str | None = None


class StandingsMember(BaseModel):
    member_id: str
    roster_name: str
    gender: str
    veteran: bool
    group: GroupPublic | None = None
    club_rating: int
    opening_rating: int | None = None
    movement: int | None = None
    rank: int
    avatar_url: str | None = None


class StandingsResponse(BaseModel):
    season_id: str
    member_count: int
    podium: list[StandingsMember]
    members: list[StandingsMember]


class MemberSeasonRating(BaseModel):
    season_id: str
    season_name: str
    club_rating: int | None = None
    withdrawn: bool


class MemberPublic(BaseModel):
    id: str
    roster_name: str
    gender: str
    veteran: bool
    group: GroupPublic | None = None
    avatar_url: str | None = None
    seasons: list[MemberSeasonRating]


class NoticePublic(BaseModel):
    text: str
    version: str


class ClubCapabilities(BaseModel):
    can_edit: bool
    is_admin: bool


class MemberSeasonUpsert(BaseModel):
    season_id: str
    member_id: str | None = None
    roster_name: str
    gender: str
    birth_year: int | None = None
    group_id: str | None = None
    club_rating: int | None = None


class OpenSeasonRequest(BaseModel):
    name: str = Field(min_length=1)


class SeasonOpened(BaseModel):
    id: str
    name: str


class NoticeUpdate(BaseModel):
    text: str


class OrganizerGrant(BaseModel):
    user_id: str


class ClaimCreate(BaseModel):
    member_id: str


class ClaimView(BaseModel):
    id: str
    member_id: str
    user_id: str
    status: str


class ClaimDecide(BaseModel):
    accept: bool


class PendingClaim(BaseModel):
    id: str
    member_id: str
    member_name: str | None = None
    user_id: str