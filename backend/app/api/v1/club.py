from __future__ import annotations

from fastapi import APIRouter, Depends, Query

from app.api.deps.auth import get_current_user, get_current_user_optional, require_role
from app.api.v1 import club_schemas as schemas
from app.services.club_service import ClubService

router = APIRouter(prefix="/club", tags=["club"])
service = ClubService()


@router.get("/summary", response_model=schemas.ClubSummary)
def club_summary():
    return service.get_club_summary()


@router.get("/seasons", response_model=list[schemas.SeasonListItem])
def list_seasons():
    return service.list_seasons()


@router.get("/groups", response_model=list[schemas.GroupPublic])
def list_groups():
    return service.list_groups()


@router.get("/standings", response_model=schemas.StandingsResponse)
def standings(
    season_id: str = Query(...),
    gender: str | None = None,
    group_id: str | None = None,
    veteran: bool | None = None,
    rating_min: int | None = None,
    rating_max: int | None = None,
    moved_only: bool = False,
    search: str | None = None,
    sort: str = "rank",
):
    return service.get_standings(
        season_id,
        gender=gender,
        group_id=group_id,
        veteran=veteran,
        rating_min=rating_min,
        rating_max=rating_max,
        moved_only=moved_only,
        search=search,
        sort=sort,
    )


@router.get("/members/{member_id}", response_model=schemas.MemberPublic)
def member_public(member_id: str):
    return service.get_member_public(member_id)


@router.get("/notice", response_model=schemas.NoticePublic | None)
def notice_public():
    return service.get_notice_public()


@router.get("/me/capabilities", response_model=schemas.ClubCapabilities)
def my_capabilities(user: dict | None = Depends(get_current_user_optional)):
    if not user:
        return schemas.ClubCapabilities(can_edit=False, is_admin=False)
    can = service.can_edit_club(user["user_id"], user["role"])
    return schemas.ClubCapabilities(
        can_edit=can,
        is_admin=user["role"] == "admin",
    )


@router.post("/members", response_model=schemas.MemberPublic)
def upsert_member(
    payload: schemas.MemberSeasonUpsert,
    user: dict = Depends(get_current_user),
):
    return service.upsert_member_season(
        user["user_id"],
        user["role"],
        payload.season_id,
        payload.member_id,
        roster_name=payload.roster_name,
        gender=payload.gender,
        birth_year=payload.birth_year,
        group_id=payload.group_id,
        club_rating=payload.club_rating,
    )


@router.post("/members/{member_id}/withdraw")
def withdraw_member(
    member_id: str,
    season_id: str = Query(...),
    user: dict = Depends(get_current_user),
):
    service.withdraw_member(user["user_id"], user["role"], season_id, member_id)
    return {"ok": True}


@router.post("/seasons/open", response_model=schemas.SeasonOpened)
def open_season(payload: schemas.OpenSeasonRequest, user: dict = Depends(get_current_user)):
    return service.open_next_season(user["user_id"], user["role"], payload.name)


@router.put("/notice", response_model=schemas.NoticePublic)
def set_notice(payload: schemas.NoticeUpdate, user: dict = Depends(get_current_user)):
    result = service.set_notice(user["user_id"], user["role"], payload.text)
    return result


@router.post("/organizers/grant")
def grant_organizer(
    payload: schemas.OrganizerGrant,
    _admin: dict = Depends(require_role("admin")),
):
    service.grant_organizer(_admin["user_id"], _admin["role"], payload.user_id)
    return {"ok": True}


@router.post("/organizers/revoke")
def revoke_organizer(
    payload: schemas.OrganizerGrant,
    _admin: dict = Depends(require_role("admin")),
):
    service.revoke_organizer(_admin["user_id"], _admin["role"], payload.user_id)
    return {"ok": True}


@router.post("/claims", response_model=schemas.ClaimView)
def submit_claim(payload: schemas.ClaimCreate, user: dict = Depends(get_current_user)):
    return service.submit_claim(user["user_id"], payload.member_id)


@router.get("/claims/pending", response_model=list[schemas.PendingClaim])
def pending_claims(user: dict = Depends(get_current_user)):
    return service.list_pending_claims(user["user_id"], user["role"])


@router.post("/claims/{claim_id}/decide", response_model=schemas.ClaimView)
def decide_claim(
    claim_id: str,
    payload: schemas.ClaimDecide,
    user: dict = Depends(get_current_user),
):
    return service.decide_claim(user["user_id"], user["role"], claim_id, payload.accept)