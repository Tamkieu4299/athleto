from __future__ import annotations

import pytest

from app.core.store import store
from app.services.club_seed import seed_club_if_missing
from app.services.club_service import ClubService


@pytest.fixture(autouse=True)
def fresh_club():
    store.club = None
    store.club_groups.clear()
    store.club_seasons.clear()
    store.club_members.clear()
    store.club_season_entries.clear()
    store.club_notice = None
    store.club_organizers.clear()
    store.club_claims.clear()
    store.counters.pop("season", None)
    store.counters.pop("member", None)
    store.counters.pop("group", None)
    seed_club_if_missing()
    yield


def test_tied_ratings_share_rank_and_skip():
    svc = ClubService()
    data = svc.get_standings("season_2")
    ranks = {m["roster_name"]: m["rank"] for m in data["members"]}
    assert ranks["Trần Thị Bích"] == ranks["Lê Hoàng Nam"] == 2
    assert ranks["Nguyễn Văn An"] == 1
    assert ranks["Hoàng Văn Đức"] == 4
    assert len(data["podium"]) == 3


def test_movement_empty_opening_excluded_from_moved_only():
    svc = ClubService()
    all_rows = svc.get_standings("season_2")
    moved = svc.get_standings("season_2", moved_only=True)
    names_all = {m["roster_name"] for m in all_rows["members"]}
    assert "Hoàng Văn Đức" in names_all
    names_moved = {m["roster_name"] for m in moved["members"]}
    assert "Hoàng Văn Đức" not in names_moved


def test_search_folds_diacritics():
    svc = ClubService()
    data = svc.get_standings("season_2", search="Nguyen")
    assert any("Nguyễn" in m["roster_name"] for m in data["members"])