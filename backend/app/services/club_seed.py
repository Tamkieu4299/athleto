from __future__ import annotations

from datetime import datetime, timezone

from app.core.store import store
from app.models.club import MemberGender, SeasonStatus


def seed_club_if_missing() -> None:
    if store.club is not None:
        return

    now = datetime.now(timezone.utc)
    store.club = {
        "id": "club_1",
        "display_name": "Câu lạc bộ Tennis Athleto",
        "veteran_birth_year_on_or_before": 1979,
    }

    groups = [
        {"id": "group_1", "name": "Nhóm A", "short_code": "A"},
        {"id": "group_2", "name": "Nhóm B", "short_code": "B"},
    ]
    for g in groups:
        store.club_groups[g["id"]] = g
    store.counters["group"] = len(groups)

    seasons = [
        {
            "id": "season_1",
            "name": "2024",
            "status": SeasonStatus.closed.value,
            "opened_at": now.isoformat(),
            "closed_at": now.isoformat(),
        },
        {
            "id": "season_2",
            "name": "2025",
            "status": SeasonStatus.open.value,
            "opened_at": now.isoformat(),
            "closed_at": None,
        },
    ]
    for s in seasons:
        store.club_seasons[s["id"]] = s
    store.counters["season"] = len(seasons)

    members = [
        {
            "id": "member_1",
            "roster_name": "Nguyễn Văn An",
            "gender": MemberGender.male.value,
            "birth_year": 1985,
            "group_id": "group_1",
            "phone": "+84-900-0001",
            "home": "Quận 1",
        },
        {
            "id": "member_2",
            "roster_name": "Trần Thị Bích",
            "gender": MemberGender.female.value,
            "birth_year": 1992,
            "group_id": "group_1",
            "phone": "+84-900-0002",
            "home": "Quận 3",
        },
        {
            "id": "member_3",
            "roster_name": "Lê Hoàng Nam",
            "gender": MemberGender.male.value,
            "birth_year": 1975,
            "group_id": "group_2",
            "phone": "+84-900-0003",
            "home": "Quận 7",
        },
        {
            "id": "member_4",
            "roster_name": "Phạm Minh Châu",
            "gender": MemberGender.unspecified.value,
            "birth_year": 2000,
            "group_id": "group_2",
            "phone": "+84-900-0004",
            "home": "Thủ Đức",
        },
        {
            "id": "member_5",
            "roster_name": "Hoàng Văn Đức",
            "gender": MemberGender.male.value,
            "birth_year": 1988,
            "group_id": "group_1",
            "phone": "+84-900-0005",
            "home": "Bình Thạnh",
        },
    ]
    for m in members:
        store.club_members[m["id"]] = m
    store.counters["member"] = len(members)

    # 2024 closed season ratings
    store.club_season_entries["season_1"]["member_1"] = {
        "club_rating": 1200,
        "opening_rating": None,
        "withdrawn": False,
    }
    store.club_season_entries["season_1"]["member_2"] = {
        "club_rating": 1180,
        "opening_rating": None,
        "withdrawn": False,
    }
    store.club_season_entries["season_1"]["member_3"] = {
        "club_rating": 1150,
        "opening_rating": None,
        "withdrawn": False,
    }

    # 2025 open season — tie on 1200 for podium demo
    store.club_season_entries["season_2"]["member_1"] = {
        "club_rating": 1220,
        "opening_rating": 1200,
        "withdrawn": False,
    }
    store.club_season_entries["season_2"]["member_2"] = {
        "club_rating": 1200,
        "opening_rating": 1180,
        "withdrawn": False,
    }
    store.club_season_entries["season_2"]["member_3"] = {
        "club_rating": 1200,
        "opening_rating": 1150,
        "withdrawn": False,
    }
    store.club_season_entries["season_2"]["member_5"] = {
        "club_rating": 1100,
        "opening_rating": None,
        "withdrawn": False,
    }

    store.club_notice = {
        "text": "Chào mừng đến với bảng xếp hạng mùa giải 2025!",
        "updated_at": now.isoformat(),
    }

    # Demo organizer (Marcus is court_manager only; Sarah can maintain the ladder)
    store.club_organizers["user_2"] = True