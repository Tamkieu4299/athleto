from __future__ import annotations

from datetime import datetime, timezone
from typing import Any

from app.core.exceptions import ForbiddenError, NotFoundError, ValidationError
from app.core.store import store
from app.models.club import ClaimStatus, MemberGender, SeasonStatus
from app.utils.vietnamese import fold_vietnamese


class ClubService:
    def _require_club(self) -> dict:
        if not store.club:
            raise NotFoundError("Club not configured")
        return store.club

    def is_veteran(self, birth_year: int | None) -> bool:
        club = self._require_club()
        if birth_year is None:
            return False
        threshold = club.get("veteran_birth_year_on_or_before")
        if threshold is None:
            return False
        return birth_year <= int(threshold)

    def can_edit_club(self, user_id: str, role: str) -> bool:
        if role == "admin":
            return True
        return bool(store.club_organizers.get(user_id))

    def list_seasons(self) -> list[dict]:
        self._require_club()
        open_id = next(
            (s["id"] for s in store.club_seasons.values() if s["status"] == SeasonStatus.open.value),
            None,
        )
        seasons = sorted(store.club_seasons.values(), key=lambda s: s["name"], reverse=True)
        return [
            {
                "id": s["id"],
                "name": s["name"],
                "status": s["status"],
                "is_open": s["id"] == open_id,
            }
            for s in seasons
        ]

    def _season_or_404(self, season_id: str) -> dict:
        season = store.club_seasons.get(season_id)
        if not season:
            raise NotFoundError("Season not found")
        return season

    def _movement(self, entry: dict) -> int | None:
        opening = entry.get("opening_rating")
        rating = entry.get("club_rating")
        if opening is None or rating is None:
            return None
        return int(rating) - int(opening)

    def _group_public(self, group_id: str | None) -> dict | None:
        if not group_id:
            return None
        g = store.club_groups.get(group_id)
        if not g:
            return None
        return {"id": g["id"], "name": g["name"], "short_code": g.get("short_code")}

    def _avatar_for_member(self, member_id: str) -> str | None:
        member = store.club_members.get(member_id)
        if not member:
            return None
        user_id = member.get("claimed_user_id")
        if not user_id:
            return None
        profile = next((p for p in store.profiles.values() if p.get("user_id") == user_id), None)
        if profile:
            return profile.get("avatar_url")
        return None

    def _base_standings_rows(self, season_id: str) -> list[dict]:
        entries = store.club_season_entries.get(season_id, {})
        rows: list[dict] = []
        for member_id, entry in entries.items():
            if entry.get("withdrawn"):
                continue
            rating = entry.get("club_rating")
            if rating is None:
                continue
            member = store.club_members.get(member_id)
            if not member:
                continue
            movement = self._movement(entry)
            rows.append(
                {
                    "member_id": member_id,
                    "roster_name": member["roster_name"],
                    "gender": member["gender"],
                    "veteran": self.is_veteran(member.get("birth_year")),
                    "group": self._group_public(member.get("group_id")),
                    "club_rating": int(rating),
                    "opening_rating": entry.get("opening_rating"),
                    "movement": movement,
                    "avatar_url": self._avatar_for_member(member_id),
                }
            )
        return rows

    def _assign_ranks(self, rows: list[dict], sort_key: str) -> list[dict]:
        if sort_key == "name":
            rows.sort(key=lambda r: fold_vietnamese(r["roster_name"]))
        elif sort_key == "rise":
            rows.sort(
                key=lambda r: (
                    r["movement"] is None,
                    -(r["movement"] or 0),
                    fold_vietnamese(r["roster_name"]),
                ),
            )
        elif sort_key == "fall":
            rows.sort(
                key=lambda r: (
                    r["movement"] is None,
                    (r["movement"] or 0),
                    fold_vietnamese(r["roster_name"]),
                ),
            )
        else:
            rows.sort(
                key=lambda r: (-r["club_rating"], fold_vietnamese(r["roster_name"])),
            )

        ranked: list[dict] = []
        prev_rating: int | None = None
        rank = 0
        index = 0
        for row in rows:
            index += 1
            if prev_rating != row["club_rating"]:
                rank = index
                prev_rating = row["club_rating"]
            ranked.append({**row, "rank": rank})
        return ranked

    def get_standings(
        self,
        season_id: str,
        *,
        gender: str | None = None,
        group_id: str | None = None,
        veteran: bool | None = None,
        rating_min: int | None = None,
        rating_max: int | None = None,
        moved_only: bool = False,
        search: str | None = None,
        sort: str = "rank",
    ) -> dict:
        self._season_or_404(season_id)
        rows = self._base_standings_rows(season_id)
        rows = self._assign_ranks(rows, "rank" if sort == "rank" else sort)

        if gender in (MemberGender.male.value, MemberGender.female.value):
            rows = [r for r in rows if r["gender"] == gender]
        if group_id:
            rows = [r for r in rows if r.get("group") and r["group"]["id"] == group_id]
        if veteran is not None:
            rows = [r for r in rows if r["veteran"] is veteran]
        if rating_min is not None:
            rows = [r for r in rows if r["club_rating"] >= rating_min]
        if rating_max is not None:
            rows = [r for r in rows if r["club_rating"] <= rating_max]
        if moved_only:
            rows = [r for r in rows if r["movement"] is not None and r["movement"] != 0]
        if search:
            q = fold_vietnamese(search.strip())
            if q:

                def matches(row: dict) -> bool:
                    if q in fold_vietnamese(row["roster_name"]):
                        return True
                    g = row.get("group")
                    if g:
                        if g.get("short_code") and q in fold_vietnamese(g["short_code"]):
                            return True
                        if q in fold_vietnamese(g["name"]):
                            return True
                    return False

                rows = [r for r in rows if matches(r)]

        if sort != "rank":
            rows = self._assign_ranks(
                [{k: v for k, v in r.items() if k != "rank"} for r in rows],
                sort,
            )

        podium = [r for r in rows if r["rank"] <= 3]
        return {
            "season_id": season_id,
            "member_count": len(rows),
            "podium": podium,
            "members": rows,
        }

    def get_member_public(self, member_id: str) -> dict:
        self._require_club()
        member = store.club_members.get(member_id)
        if not member:
            raise NotFoundError("Member not found")
        seasons_out = []
        for season in sorted(store.club_seasons.values(), key=lambda s: s["name"], reverse=True):
            entry = store.club_season_entries.get(season["id"], {}).get(member_id)
            seasons_out.append(
                {
                    "season_id": season["id"],
                    "season_name": season["name"],
                    "club_rating": entry.get("club_rating") if entry else None,
                    "withdrawn": bool(entry.get("withdrawn")) if entry else False,
                }
            )
        return {
            "id": member["id"],
            "roster_name": member["roster_name"],
            "gender": member["gender"],
            "veteran": self.is_veteran(member.get("birth_year")),
            "group": self._group_public(member.get("group_id")),
            "avatar_url": self._avatar_for_member(member_id),
            "seasons": seasons_out,
        }

    def get_notice_public(self) -> dict | None:
        if not store.club_notice or not store.club_notice.get("text"):
            return None
        n = store.club_notice
        return {
            "text": n["text"],
            "version": n.get("updated_at") or n["text"],
        }

    def list_groups(self) -> list[dict]:
        self._require_club()
        return [
            g
            for gid in store.club_groups
            if (g := self._group_public(gid)) is not None
        ]

    def get_club_summary(self) -> dict:
        club = self._require_club()
        return {
            "display_name": club["display_name"],
        }

    # --- organizer/admin writes ---

    def upsert_member_season(
        self,
        user_id: str,
        role: str,
        season_id: str,
        member_id: str | None,
        *,
        roster_name: str,
        gender: str,
        birth_year: int | None,
        group_id: str | None,
        club_rating: int | None,
    ) -> dict:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        season = self._season_or_404(season_id)
        if season["status"] != SeasonStatus.open.value:
            raise ForbiddenError("Season is closed")

        if gender not in {g.value for g in MemberGender}:
            raise ValidationError("Invalid gender")
        if group_id and group_id not in store.club_groups:
            raise ValidationError("Unknown group")

        if member_id and member_id in store.club_members:
            member = store.club_members[member_id]
            member.update(
                {
                    "roster_name": roster_name,
                    "gender": gender,
                    "birth_year": birth_year,
                    "group_id": group_id,
                }
            )
        else:
            member_id = store.next_id("member")
            store.club_members[member_id] = {
                "id": member_id,
                "roster_name": roster_name,
                "gender": gender,
                "birth_year": birth_year,
                "group_id": group_id,
                "phone": None,
                "home": None,
                "claimed_user_id": None,
            }

        entries = store.club_season_entries.setdefault(season_id, {})
        entry = entries.setdefault(
            member_id,
            {"club_rating": None, "opening_rating": None, "withdrawn": False},
        )
        entry["club_rating"] = club_rating
        return self.get_member_public(member_id)

    def withdraw_member(self, user_id: str, role: str, season_id: str, member_id: str) -> None:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        season = self._season_or_404(season_id)
        if season["status"] != SeasonStatus.open.value:
            raise ForbiddenError("Season is closed")
        entry = store.club_season_entries.get(season_id, {}).get(member_id)
        if not entry:
            raise NotFoundError("Member not in season")
        entry["withdrawn"] = True

    def open_next_season(self, user_id: str, role: str, name: str) -> dict:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        open_season = next(
            (s for s in store.club_seasons.values() if s["status"] == SeasonStatus.open.value),
            None,
        )
        now = datetime.now(timezone.utc).isoformat()
        if open_season:
            open_season["status"] = SeasonStatus.closed.value
            open_season["closed_at"] = now
            prev_entries = store.club_season_entries.get(open_season["id"], {})
        else:
            prev_entries = {}

        new_id = store.next_id("season")
        store.club_seasons[new_id] = {
            "id": new_id,
            "name": name,
            "status": SeasonStatus.open.value,
            "opened_at": now,
            "closed_at": None,
        }
        new_entries: dict[str, dict] = {}
        for member_id in store.club_members:
            prev = prev_entries.get(member_id, {})
            closing = prev.get("club_rating")
            new_entries[member_id] = {
                "club_rating": closing,
                "opening_rating": closing,
                "withdrawn": False,
            }
        store.club_season_entries[new_id] = new_entries
        return {"id": new_id, "name": name}

    def set_notice(self, user_id: str, role: str, text: str) -> dict:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        now = datetime.now(timezone.utc).isoformat()
        store.club_notice = {"text": text, "updated_at": now}
        return self.get_notice_public() or {"text": "", "version": now}

    def grant_organizer(self, user_id: str, role: str, target_user_id: str) -> None:
        if role != "admin":
            raise ForbiddenError("Admin required")
        if target_user_id not in store.users:
            raise NotFoundError("User not found")
        store.club_organizers[target_user_id] = True

    def revoke_organizer(self, user_id: str, role: str, target_user_id: str) -> None:
        if role != "admin":
            raise ForbiddenError("Admin required")
        store.club_organizers.pop(target_user_id, None)

    def list_organizers(self) -> list[str]:
        return list(store.club_organizers.keys())

    def submit_claim(self, user_id: str, member_id: str) -> dict:
        if member_id not in store.club_members:
            raise NotFoundError("Member not found")
        member = store.club_members[member_id]
        if member.get("claimed_user_id"):
            raise ValidationError("Member already claimed")
        for claim in store.club_claims.values():
            if claim["member_id"] == member_id and claim["status"] == ClaimStatus.pending.value:
                raise ValidationError("Claim already pending for this member")
            if claim["user_id"] == user_id and claim["status"] == ClaimStatus.accepted.value:
                raise ValidationError("User already has an accepted claim")
        for claim in store.club_claims.values():
            if claim["user_id"] == user_id and claim["status"] == ClaimStatus.pending.value:
                raise ValidationError("User already has a pending claim")
        claim_id = store.next_id("claim")
        claim = {
            "id": claim_id,
            "member_id": member_id,
            "user_id": user_id,
            "status": ClaimStatus.pending.value,
        }
        store.club_claims[claim_id] = claim
        return claim

    def decide_claim(self, user_id: str, role: str, claim_id: str, accept: bool) -> dict:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        claim = store.club_claims.get(claim_id)
        if not claim or claim["status"] != ClaimStatus.pending.value:
            raise NotFoundError("Pending claim not found")
        if accept:
            member = store.club_members[claim["member_id"]]
            if member.get("claimed_user_id"):
                raise ValidationError("Member already claimed")
            claim["status"] = ClaimStatus.accepted.value
            member["claimed_user_id"] = claim["user_id"]
        else:
            claim["status"] = ClaimStatus.refused.value
        return claim

    def list_pending_claims(self, user_id: str, role: str) -> list[dict]:
        if not self.can_edit_club(user_id, role):
            raise ForbiddenError("Organizer access required")
        out = []
        for c in store.club_claims.values():
            if c["status"] != ClaimStatus.pending.value:
                continue
            m = store.club_members.get(c["member_id"], {})
            out.append(
                {
                    "id": c["id"],
                    "member_id": c["member_id"],
                    "member_name": m.get("roster_name"),
                    "user_id": c["user_id"],
                }
            )
        return out