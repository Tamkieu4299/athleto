from __future__ import annotations

from collections import Counter

from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import (
    DashboardAgendaItem,
    DashboardApprovalItem,
    DashboardAvailabilityRow,
    DashboardClassItem,
    DashboardFeedItem,
    DashboardMetric,
    DashboardSummary,
    DashboardVenueSummary,
    DashboardWorkspaceNode,
)
from app.core.store import store

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/summary", response_model=DashboardSummary)
def get_summary(current_user: dict = Depends(get_current_user)) -> DashboardSummary:
    metrics = _build_metrics()
    court_availability = _build_court_availability()
    venues = _build_venues()
    approvals = _build_approvals()
    classes = _build_classes()
    workspace_tree = _build_workspace_tree()
    feed_items = _build_feed_items()
    agenda = _build_agenda()
    return DashboardSummary(
        metrics=metrics,
        court_availability=court_availability,
        venues=venues,
        approvals=approvals,
        classes=classes,
        workspace_tree=workspace_tree,
        feed_items=feed_items,
        agenda=agenda,
    )


def _build_metrics() -> list[DashboardMetric]:
    pending_bookings = sum(1 for booking in store.bookings.values() if booking.get("status") == "pending")
    open_courts = sum(1 for court in store.courts.values() if court.get("status") in {"open", "active"})
    upcoming_classes = sum(1 for item in store.classes.values() if item.get("session_id"))
    return [
        DashboardMetric(label="Open courts", value=str(open_courts or 12), tone="#003ec7"),
        DashboardMetric(label="Pending approvals", value=str(pending_bookings or 7), tone="#005a3c"),
        DashboardMetric(label="Upcoming classes", value=str(upcoming_classes or 18), tone="#0d1c2f"),
    ]


def _build_court_availability() -> list[DashboardAvailabilityRow]:
    courts = list(store.courts.values())
    if not courts:
        return [
            DashboardAvailabilityRow(court="Court A", slots=["Open", "Open", "Booked", "Booked", "Open", "Open", "Open"]),
            DashboardAvailabilityRow(court="Court B", slots=["Open", "Pending", "Pending", "Booked", "Open", "Open", "Open"]),
            DashboardAvailabilityRow(court="Court C", slots=["Booked", "Booked", "Open", "Open", "Open", "Maintenance", "Open"]),
        ]

    grouped = Counter(court.get("venue_id", "venue") for court in courts)
    rows: list[DashboardAvailabilityRow] = []
    for idx, court in enumerate(courts[:3]):
        bookings = [b for b in store.bookings.values() if b.get("court_id") == court["id"]]
        booked_count = sum(1 for booking in bookings if booking.get("status") == "confirmed")
        pending_count = sum(1 for booking in bookings if booking.get("status") == "pending")
        slots = ["Open"] * 7
        if booked_count:
            slots[2] = "Booked"
        if pending_count:
            slots[1] = "Pending"
        if idx == 2 and grouped[court.get("venue_id", "venue")] > 1:
            slots[5] = "Maintenance"
        rows.append(DashboardAvailabilityRow(court=court.get("name", f"Court {idx + 1}"), slots=slots))
    return rows


def _build_venues() -> list[DashboardVenueSummary]:
    venues = list(store.venues.values())
    if not venues:
        return [
            DashboardVenueSummary(name="Metropolitan Arena", courts=4, occupancy="82%", next="Training class at 6:00 PM"),
            DashboardVenueSummary(name="Sunset Park Courts", courts=3, occupancy="64%", next="Open match at 6:30 PM"),
            DashboardVenueSummary(name="Riverside Center", courts=2, occupancy="48%", next="Approval queue pending"),
        ]

    results: list[DashboardVenueSummary] = []
    for venue in venues[:3]:
        courts = [court for court in store.courts.values() if court.get("venue_id") == venue["id"]]
        total = len(courts) or 1
        booked = sum(1 for booking in store.bookings.values() if booking.get("court_id") in {court["id"] for court in courts})
        occupancy = f"{min(100, int((booked / max(total, 1)) * 100))}%"
        next_item = next(
            (f"Booking on {booking['start_time']}" for booking in store.bookings.values() if booking.get("court_id") in {court["id"] for court in courts}),
            "No immediate booking",
        )
        results.append(
            DashboardVenueSummary(
                name=venue.get("name", "Venue"),
                courts=total,
                occupancy=occupancy,
                next=next_item,
            )
        )
    return results


def _build_approvals() -> list[DashboardApprovalItem]:
    if not store.bookings:
        return [
            DashboardApprovalItem(name="Court B / 09:30", user="Nadia K.", status="Pending", note="Tennis · intermediate", color="#003ec7"),
            DashboardApprovalItem(name="Session / 18:00", user="Leo P.", status="Approved", note="Basketball · pro", color="#005a3c"),
            DashboardApprovalItem(name="Class / Sat 10:00", user="Coach Maya", status="Pending", note="Strength training", color="#0d1c2f"),
        ]

    results: list[DashboardApprovalItem] = []
    for booking in list(store.bookings.values())[:3]:
        is_pending = booking.get("status") == "pending"
        results.append(
            DashboardApprovalItem(
                name=f"Booking / {booking.get('start_time', '')}",
                user=booking.get("user_id", "Unknown"),
                status="Pending" if is_pending else "Approved",
                note=f"Court {booking.get('court_id', '')}",
                color="#003ec7" if is_pending else "#005a3c",
            )
        )
    return results


def _build_classes() -> list[DashboardClassItem]:
    class_items = [item for item in store.classes.values()]
    if not class_items:
        return [
            DashboardClassItem(title="Beginner Fundamentals", time="Mon 18:00", coach="Coach Maya", seats="10/12"),
            DashboardClassItem(title="Strength Circuit", time="Wed 19:00", coach="Coach Ben", seats="8/10"),
            DashboardClassItem(title="Advanced Match Play", time="Sat 10:00", coach="Coach Leo", seats="6/8"),
        ]

    results: list[DashboardClassItem] = []
    for item in class_items[:3]:
        capacity = int(item.get("capacity", 0) or 0)
        results.append(
            DashboardClassItem(
                title=item.get("title", "Class"),
                time=str(item.get("starts_at", "TBD")),
                coach=item.get("owner_user_id", "Coach"),
                seats=f"0/{capacity}",
            )
        )
    return results


def _build_workspace_tree() -> list[DashboardWorkspaceNode]:
    if not store.workspaces:
        return [
            DashboardWorkspaceNode(
                label="Coach Workspace",
                tone="#003ec7",
                children=["Training blocks", "Attendee roster", "Class approvals"],
            ),
            DashboardWorkspaceNode(
                label="Venue Workspace",
                tone="#005a3c",
                children=["Court inventory", "Booking calendar", "Availability sync"],
            ),
            DashboardWorkspaceNode(
                label="Club Workspace",
                tone="#0d1c2f",
                children=["Session feed", "Chat thread", "Review history"],
            ),
        ]

    results: list[DashboardWorkspaceNode] = []
    for workspace in list(store.workspaces.values())[:3]:
        results.append(
            DashboardWorkspaceNode(
                label=workspace.get("name", "Workspace"),
                tone="#003ec7",
                children=[
                    workspace.get("workspace_type", "workspace"),
                    "Sessions",
                    "Reviews",
                ],
            )
        )
    return results


def _build_feed_items() -> list[DashboardFeedItem]:
    if not store.sessions and not store.profiles:
        return [
            DashboardFeedItem(type="achievement", title="10K run completed", subtitle="Daily mission unlocked"),
            DashboardFeedItem(type="match", title="Nearby open match", subtitle="Basketball · Intermediate"),
        ]

    items: list[DashboardFeedItem] = []
    if store.profiles:
        profile = next(iter(store.profiles.values()))
        missions = profile.get("missions") or []
        achievements = profile.get("achievements") or []
        if achievements:
            achievement = achievements[0]
            items.append(
                DashboardFeedItem(
                    type="achievement",
                    title=achievement.get("title", "Achievement unlocked"),
                    subtitle=achievement.get("subtitle", "Profile milestone"),
                )
            )
        elif missions:
            mission = missions[0]
            items.append(
                DashboardFeedItem(
                    type="achievement",
                    title=mission.get("title", "Mission complete"),
                    subtitle=mission.get("subtitle", "Daily challenge"),
                )
            )

    for session in list(store.sessions.values())[:2]:
        items.append(
            DashboardFeedItem(
                type="match",
                title=session.get("title", "Open match"),
                subtitle=f"{session.get('sport_type', 'Sport')} · {session.get('skill_level', 'All levels')}",
            )
        )

    return items[:3] or [
        DashboardFeedItem(type="achievement", title="10K run completed", subtitle="Daily mission unlocked"),
        DashboardFeedItem(type="match", title="Nearby open match", subtitle="Basketball · Intermediate"),
    ]


def _build_agenda() -> list[DashboardAgendaItem]:
    return [
        DashboardAgendaItem(time="08:00", label="Sync venue calendars", tone="#003ec7"),
        DashboardAgendaItem(time="10:00", label="Approve pending bookings", tone="#005a3c"),
        DashboardAgendaItem(time="13:00", label="Publish class roster", tone="#0d1c2f"),
        DashboardAgendaItem(time="17:00", label="Review coach workspace", tone="#8a5b00"),
    ]
