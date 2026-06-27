from __future__ import annotations

from datetime import datetime, timedelta

from app.core.store import store
from app.models.entities import ApprovalMode, JoinStatus


def seed_data() -> None:
    if store.sessions:
        return

    now = datetime.now()

    venues = [
        {
            "id": store.next_id("venue"),
            "owner_user_id": "user_1",
            "name": "Metropolitan Arena",
            "address": "123 Main St, Brooklyn, NY",
            "location": {"lat": 40.6782, "lon": -73.9442},
            "contact_phone": "+1-555-0100",
            "status": "active",
        },
        {
            "id": store.next_id("venue"),
            "owner_user_id": "user_1",
            "name": "Sunset Park Courts",
            "address": "456 Park Ave, Brooklyn, NY",
            "location": {"lat": 40.6452, "lon": -74.0124},
            "contact_phone": "+1-555-0200",
            "status": "active",
        },
    ]
    for v in venues:
        store.venues[v["id"]] = v

    courts = [
        {"id": store.next_id("court"), "venue_id": venues[0]["id"], "name": "Court A", "sport_type": "Basketball", "surface_type": "Hardwood", "skill_level": "Intermediate", "status": "open", "location": {"lat": 40.6783, "lon": -73.9441}},
        {"id": store.next_id("court"), "venue_id": venues[0]["id"], "name": "Court B", "sport_type": "Tennis", "surface_type": "Clay", "skill_level": "Advanced", "status": "open", "location": {"lat": 40.6784, "lon": -73.9440}},
        {"id": store.next_id("court"), "venue_id": venues[0]["id"], "name": "Court C", "sport_type": "Multi-sport", "surface_type": "Turf", "skill_level": "All levels", "status": "open", "location": {"lat": 40.6785, "lon": -73.9439}},
        {"id": store.next_id("court"), "venue_id": venues[1]["id"], "name": "Court A", "sport_type": "Basketball", "surface_type": "Concrete", "skill_level": "Pro", "status": "open", "location": {"lat": 40.6453, "lon": -74.0123}},
        {"id": store.next_id("court"), "venue_id": venues[1]["id"], "name": "Court B", "sport_type": "Tennis", "surface_type": "Hard", "skill_level": "Intermediate", "status": "open", "location": {"lat": 40.6454, "lon": -74.0122}},
        {"id": store.next_id("court"), "venue_id": venues[1]["id"], "name": "Court C", "sport_type": "Pickleball", "surface_type": "Acrylic", "skill_level": "Beginner", "status": "maintenance", "location": {"lat": 40.6455, "lon": -74.0121}},
    ]
    for c in courts:
        store.courts[c["id"]] = c

    sessions = [
        {
            "id": store.next_id("session"),
            "host_user_id": "user_1",
            "workspace_type": "match",
            "context_id": None,
            "title": "3v3 Basketball – Downtown",
            "sport_type": "Basketball",
            "skill_level": "Pro",
            "location": {"name": "Sunset Park, Brooklyn"},
            "starts_at": (now + timedelta(hours=2)).isoformat(),
            "ends_at": (now + timedelta(hours=3)).isoformat(),
            "capacity": 6,
            "approval_mode": ApprovalMode.auto_accept.value,
            "status": "open",
        },
        {
            "id": store.next_id("session"),
            "host_user_id": "user_1",
            "workspace_type": "match",
            "context_id": None,
            "title": "Weekend Tennis Rally",
            "sport_type": "Tennis",
            "skill_level": "Intermediate",
            "location": {"name": "Central Courts"},
            "starts_at": (now + timedelta(days=1, hours=10)).isoformat(),
            "ends_at": (now + timedelta(days=1, hours=12)).isoformat(),
            "capacity": 8,
            "approval_mode": ApprovalMode.manual_verify.value,
            "status": "open",
        },
        {
            "id": store.next_id("session"),
            "host_user_id": "user_1",
            "workspace_type": "match",
            "context_id": None,
            "title": "5v5 Soccer Scrimmage",
            "sport_type": "Soccer",
            "skill_level": "All Levels",
            "location": {"name": "Field 4, Metropolitan Arena"},
            "starts_at": (now + timedelta(days=2, hours=9)).isoformat(),
            "ends_at": (now + timedelta(days=2, hours=11)).isoformat(),
            "capacity": 10,
            "approval_mode": ApprovalMode.auto_accept.value,
            "status": "open",
        },
    ]
    for s in sessions:
        store.sessions[s["id"]] = s
        store.participants[s["id"]] = []
        store.chats[s["id"]] = {"id": store.next_id("chat"), "session_id": s["id"], "messages": []}

    workspaces = [
        {
            "id": store.next_id("workspace"),
            "owner_user_id": "user_1",
            "workspace_type": "coach",
            "name": "Coach Workspace",
            "description": "Training blocks, attendee roster, and class approvals.",
            "status": "active",
        },
        {
            "id": store.next_id("workspace"),
            "owner_user_id": "user_1",
            "workspace_type": "venue",
            "name": "Venue Workspace",
            "description": "Court inventory, booking calendar, and availability sync.",
            "status": "active",
        },
    ]
    for w in workspaces:
        store.workspaces[w["id"]] = w

    classes = [
        {
            "id": store.next_id("class"),
            "workspace_id": workspaces[0]["id"],
            "session_id": sessions[1]["id"],
            "title": "Beginner Fundamentals",
            "description": "Learn the basics of Tennis.",
            "sport_type": "Tennis",
            "skill_level": "Beginner",
            "status": "published",
        },
        {
            "id": store.next_id("class"),
            "workspace_id": workspaces[0]["id"],
            "session_id": sessions[2]["id"],
            "title": "Strength Circuit",
            "description": "Full body strength training circuit.",
            "sport_type": "Fitness",
            "skill_level": "Intermediate",
            "status": "published",
        },
    ]
    for cl in classes:
        store.classes[cl["id"]] = cl
