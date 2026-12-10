from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass, field


@dataclass
class AppStore:
    users: dict[str, dict] = field(default_factory=dict)
    profiles: dict[str, dict] = field(default_factory=dict)
    venues: dict[str, dict] = field(default_factory=dict)
    courts: dict[str, dict] = field(default_factory=dict)
    bookings: dict[str, dict] = field(default_factory=dict)
    sessions: dict[str, dict] = field(default_factory=dict)
    participants: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    chats: dict[str, dict] = field(default_factory=dict)
    reviews: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    workspaces: dict[str, dict] = field(default_factory=dict)
    classes: dict[str, dict] = field(default_factory=dict)
    search_index: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    counters: dict[str, int] = field(default_factory=lambda: defaultdict(int))
    venue_managers: dict[str, dict] = field(default_factory=dict)
    court_blocks: dict[str, dict] = field(default_factory=dict)
    court_posts: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    court_reviews: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    session_posts: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    session_reviews: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    notifications: dict[str, list[dict]] = field(default_factory=lambda: defaultdict(list))
    # Tennis community club (single club; see ADR 0002)
    club: dict | None = None
    club_groups: dict[str, dict] = field(default_factory=dict)
    club_seasons: dict[str, dict] = field(default_factory=dict)
    club_members: dict[str, dict] = field(default_factory=dict)
    club_season_entries: dict[str, dict[str, dict]] = field(
        default_factory=lambda: defaultdict(dict)
    )
    club_notice: dict | None = None
    club_organizers: dict[str, bool] = field(default_factory=dict)
    club_claims: dict[str, dict] = field(default_factory=dict)

    def next_id(self, prefix: str) -> str:
        self.counters[prefix] += 1
        return f"{prefix}_{self.counters[prefix]}"


store = AppStore()

