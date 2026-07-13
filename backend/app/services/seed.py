from __future__ import annotations

from datetime import datetime, timedelta, timezone

import bcrypt

from app.core.store import store
from app.models.entities import ApprovalMode, BookingStatus, JoinStatus, UserRole


def _hash(password: str) -> str:
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()


def seed_data() -> None:
    if store.sessions:
        return

    now = datetime.now(timezone.utc)

    # ── Users ──────────────────────────────────────────────────────────
    users = [
        {
            "id": "user_1",
            "email": "marcus.johnson@gmail.com",
            "phone_number": "+1-555-0101",
            "password_hash": _hash("password123"),
            "role": UserRole.court_manager,
            "status": "active",
        },
        {
            "id": "user_2",
            "email": "sarah.chen@gmail.com",
            "phone_number": "+1-555-0102",
            "password_hash": _hash("password123"),
            "role": UserRole.standard_user,
            "status": "active",
        },
        {
            "id": "user_3",
            "email": "diego.rivera@gmail.com",
            "phone_number": "+1-555-0103",
            "password_hash": _hash("password123"),
            "role": UserRole.standard_user,
            "status": "active",
        },
        {
            "id": "user_4",
            "email": "emma.williams@gmail.com",
            "phone_number": "+1-555-0104",
            "password_hash": _hash("password123"),
            "role": UserRole.coach,
            "status": "active",
        },
        {
            "id": "user_5",
            "email": "james.park@gmail.com",
            "phone_number": "+1-555-0105",
            "password_hash": _hash("password123"),
            "role": UserRole.standard_user,
            "status": "active",
        },
    ]
    for u in users:
        store.users[u["id"]] = u
    store.counters["user"] = len(users)
    store.counters["profile"] = 5

    # ── Profiles ───────────────────────────────────────────────────────
    profiles = [
        {
            "id": "profile_1",
            "user_id": "user_1",
            "display_name": "Marcus Johnson",
            "bio": "Tennis enthusiast and venue owner. Running Brooklyn Tennis Club since 2019. Former college player turned community builder.",
            "avatar_url": None,
            "location": {"lat": 40.6782, "lon": -73.9442},
            "sports": ["Tennis", "Basketball"],
            "missions": [
                {"title": "Host 10 sessions this month", "progress": 0.7, "reward": "+200 XP"},
                {"title": "Get 5 five-star reviews", "progress": 1.0, "reward": "Completed"},
            ],
            "achievements": [
                {"title": "Venue Pioneer", "subtitle": "First court listed in Brooklyn", "icon": "store", "earned": True},
                {"title": "Community Builder", "subtitle": "50+ active players hosted", "icon": "groups", "earned": True},
                {"title": "Court Champion", "subtitle": "Win 50 matches", "icon": "emoji_events", "earned": False},
            ],
            "media_items": [
                {"type": "image", "title": "Court 16 Opening Day", "url": "https://images.unsplash.com/photo-1554068865-ebd2f5f47d68?w=400&q=80"},
                {"type": "image", "title": "Summer Tournament 2025", "url": "https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=400&q=80"},
                {"type": "video", "title": "Pro Tips: Serve Technique", "url": "https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?w=400&q=80"},
            ],
            "review_history": [
                {"rating": 5, "comment": "Marcus runs an incredible venue. The courts are always pristine and the community is welcoming.", "reviewer": "Sarah Chen", "date": "Dec 15, 2025"},
                {"rating": 5, "comment": "Best tennis experience in NYC. Marcus personally ensures every player has a great time.", "reviewer": "Diego Rivera", "date": "Nov 28, 2025"},
            ],
        },
        {
            "id": "profile_2",
            "user_id": "user_2",
            "display_name": "Sarah Chen",
            "bio": "Competitive tennis player. USTA 4.5 rating. Always looking for a good rally. Former D1 doubles player.",
            "avatar_url": None,
            "location": {"lat": 40.7128, "lon": -74.0060},
            "sports": ["Tennis", "Badminton"],
            "missions": [
                {"title": "Win 3 matches this week", "progress": 0.67, "reward": "+150 XP"},
                {"title": "Play 5 sessions", "progress": 0.8, "reward": "+100 XP"},
            ],
            "achievements": [
                {"title": "Rally Queen", "subtitle": "Longest rally: 47 shots", "icon": "sports_tennis", "earned": True},
                {"title": "Unbeaten Streak", "subtitle": "7 wins in a row", "icon": "local_fire_department", "earned": True},
                {"title": "Speed Demon", "subtitle": "Top serve: 112 mph", "icon": "bolt", "earned": True},
                {"title": "Iron Man", "subtitle": "Play 100 sessions", "icon": "fitness_center", "earned": False},
            ],
            "media_items": [
                {"type": "image", "title": "USTA Tournament Win", "url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=400&q=80"},
                {"type": "video", "title": "Match Point Highlight", "url": "https://images.unsplash.com/photo-1554068865-ebd2f5f47d68?w=400&q=80"},
                {"type": "image", "title": "Training at Chelsea Piers", "url": "https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=400&q=80"},
            ],
            "review_history": [
                {"rating": 5, "comment": "Sarah is an incredible doubles partner. Her court awareness is next level.", "reviewer": "James Park", "date": "Dec 10, 2025"},
                {"rating": 4, "comment": "Great sportsmanship and always brings positive energy to the court.", "reviewer": "Emma Williams", "date": "Nov 22, 2025"},
            ],
        },
        {
            "id": "profile_3",
            "user_id": "user_3",
            "display_name": "Diego Rivera",
            "bio": "Basketball is life. Pickup games every weekend. Point guard with crossover dreams.",
            "avatar_url": None,
            "location": {"lat": 40.6892, "lon": -73.9857},
            "sports": ["Basketball", "Soccer"],
            "missions": [
                {"title": "Score 20+ points in a game", "progress": 0.9, "reward": "+100 XP"},
                {"title": "Join 3 different sessions", "progress": 1.0, "reward": "Completed"},
            ],
            "achievements": [
                {"title": "Floor General", "subtitle": "100 assists milestone", "icon": "sports_basketball", "earned": True},
                {"title": "Clutch Player", "subtitle": "5 buzzer beaters", "icon": "emoji_events", "earned": True},
                {"title": "Iron Man", "subtitle": "Play 100 sessions", "icon": "fitness_center", "earned": False},
            ],
            "media_items": [
                {"type": "video", "title": "Crossover Compilation", "url": "https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=400&q=80"},
                {"type": "image", "title": "Fort Greene Park Courts", "url": "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=400&q=80"},
            ],
            "review_history": [
                {"rating": 5, "comment": "Diego is the best point guard in the league. His court vision is unmatched.", "reviewer": "Marcus Johnson", "date": "Dec 8, 2025"},
            ],
        },
        {
            "id": "profile_4",
            "user_id": "user_4",
            "display_name": "Emma Williams",
            "bio": "Certified tennis coach. Specializing in junior development and adult clinics. USPTA certified.",
            "avatar_url": None,
            "location": {"lat": 40.7580, "lon": -73.9855},
            "sports": ["Tennis"],
            "missions": [
                {"title": "Teach 5 clinics this month", "progress": 0.8, "reward": "+250 XP"},
            ],
            "achievements": [
                {"title": "Top Coach", "subtitle": "4.9 average rating", "icon": "school", "earned": True},
                {"title": "Mentor", "subtitle": "50 students trained", "icon": "groups", "earned": True},
            ],
            "media_items": [
                {"type": "image", "title": "Adult Tennis Clinic", "url": "https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?w=400&q=80"},
                {"type": "image", "title": "Junior Development Program", "url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=400&q=80"},
            ],
            "review_history": [
                {"rating": 5, "comment": "Emma is an amazing coach. My forehand has improved dramatically in just 3 sessions.", "reviewer": "Sarah Chen", "date": "Dec 5, 2025"},
                {"rating": 5, "comment": "Best tennis coach in Brooklyn. Patient, knowledgeable, and incredibly motivating.", "reviewer": "James Park", "date": "Nov 30, 2025"},
            ],
        },
        {
            "id": "profile_5",
            "user_id": "user_5",
            "display_name": "James Park",
            "bio": "Weekend warrior. Tennis, pickleball, anything with a racket. Competitive spirit, friendly attitude.",
            "avatar_url": None,
            "location": {"lat": 40.7282, "lon": -73.7949},
            "sports": ["Tennis", "Pickleball"],
            "missions": [
                {"title": "Win a tournament", "progress": 0.5, "reward": "+300 XP"},
            ],
            "achievements": [
                {"title": "Versatile Athlete", "subtitle": "Compete in 3+ sports", "icon": "sports", "earned": True},
                {"title": "Social Butterfly", "subtitle": "Play with 20+ unique partners", "icon": "people", "earned": True},
            ],
            "media_items": [],
            "review_history": [
                {"rating": 4, "comment": "James is always up for a game. Great doubles partner and fair competitor.", "reviewer": "Sarah Chen", "date": "Dec 1, 2025"},
            ],
        },
    ]
    for p in profiles:
        store.profiles[p["id"]] = p

    # ── Venues ─────────────────────────────────────────────────────────
    venues = [
        {
            "id": "venue_1",
            "owner_user_id": "user_1",
            "name": "Court 16 Tennis",
            "address": "159 1st Ave, New York, NY 10003",
            "location": {"lat": 40.7295, "lon": -73.9862},
            "contact_phone": "+1-212-555-0101",
            "status": "active",
            "description": "Manhattan's premier indoor tennis facility. 8 climate-controlled courts, coaching programs, and a fully stocked pro shop.",
            "images": [
                {"url": "https://images.unsplash.com-1554068865-ebd2f5f47d68?w=800&q=80"},
            ],
            "website": "https://court16.com",
        },
        {
            "id": "venue_2",
            "owner_user_id": "user_1",
            "name": "The Chelsea Piers",
            "address": "Pier 62, W 23rd St, New York, NY 10011",
            "location": {"lat": 40.7478, "lon": -74.0048},
            "contact_phone": "+1-212-555-0202",
            "status": "active",
            "description": "World-class sports complex on the Hudson River. Basketball, tennis, soccer, climbing, and more.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&q=80"},
            ],
            "website": "https://chelseapiers.com",
        },
        {
            "id": "venue_3",
            "owner_user_id": "user_1",
            "name": "Fort Greene Park Courts",
            "address": "Myrtle Ave & St Edwards St, Brooklyn, NY 11205",
            "location": {"lat": 40.6894, "lon": -73.9743},
            "contact_phone": None,
            "status": "active",
            "description": "Public outdoor courts in the heart of Fort Greene. Free first-come-first-served courts for basketball and tennis.",
            "images": [],
            "website": None,
        },
        {
            "id": "venue_4",
            "owner_user_id": "user_1",
            "name": "McCarren Park Tennis Center",
            "address": "780 Lorimer St, Brooklyn, NY 11222",
            "location": {"lat": 40.7197, "lon": -73.9527},
            "contact_phone": "+1-718-555-0303",
            "status": "active",
            "description": "Popular Williamsburg tennis facility with 6 outdoor hard courts and a rooftop viewing deck.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=800&q=80"},
            ],
            "website": None,
        },
    ]
    for v in venues:
        store.venues[v["id"]] = v

    # ── Venue Managers ─────────────────────────────────────────────────
    from app.models.entities import VenueManager

    managers = [
        VenueManager(id="vm_1", user_id="user_1", venue_id="venue_1", role="owner"),
        VenueManager(id="vm_2", user_id="user_1", venue_id="venue_2", role="owner"),
        VenueManager(id="vm_3", user_id="user_1", venue_id="venue_3", role="owner"),
        VenueManager(id="vm_4", user_id="user_1", venue_id="venue_4", role="owner"),
    ]
    for m in managers:
        store.venue_managers[m.id] = m.model_dump()

    # ── Courts ─────────────────────────────────────────────────────────
    courts = [
        {
            "id": "court_1",
            "venue_id": "venue_1",
            "name": "Center Court — Indoor Hard",
            "sport_type": "Tennis",
            "surface_type": "Hard",
            "skill_level": "Advanced",
            "status": "open",
            "location": {"lat": 40.7295, "lon": -73.9862},
            "description": "Championship-grade indoor hard court with LED lighting and heated floors. Our flagship court hosts weekly round-robins and monthly USTA-rated tournaments.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1554068865-ebd2f5f47d68?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?w=800&q=80"},
            ],
            "price_per_hour": 55.0,
            "phone": "+1-212-555-0101",
            "opening_hours": {
                "mon": {"open": "06:00", "close": "23:00"},
                "tue": {"open": "06:00", "close": "23:00"},
                "wed": {"open": "06:00", "close": "23:00"},
                "thu": {"open": "06:00", "close": "23:00"},
                "fri": {"open": "06:00", "close": "22:00"},
                "sat": {"open": "07:00", "close": "21:00"},
                "sun": {"open": "07:00", "close": "20:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_2",
            "venue_id": "venue_1",
            "name": "Court B — Clay",
            "sport_type": "Tennis",
            "surface_type": "Clay",
            "skill_level": "Intermediate",
            "status": "open",
            "location": {"lat": 40.7296, "lon": -73.9861},
            "description": "Authentic European red clay surface. Slower pace ideal for baseline rallies and developing tactical play. Daily maintenance included.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=800&q=80"},
            ],
            "price_per_hour": 50.0,
            "phone": None,
            "opening_hours": {
                "mon": {"open": "07:00", "close": "22:00"},
                "tue": {"open": "07:00", "close": "22:00"},
                "wed": {"open": "07:00", "close": "22:00"},
                "thu": {"open": "07:00", "close": "22:00"},
                "fri": {"open": "07:00", "close": "21:00"},
                "sat": {"open": "08:00", "close": "20:00"},
                "sun": {"open": "08:00", "close": "18:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_3",
            "venue_id": "venue_1",
            "name": "Court F — Practice Wall",
            "sport_type": "Tennis",
            "surface_type": "Hard",
            "skill_level": "All levels",
            "status": "open",
            "location": {"lat": 40.7294, "lon": -73.9863},
            "description": "Solo practice court with adjustable ball machine and video analysis. Perfect for drilling serves, volleys, and groundstrokes.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?w=800&q=80"},
            ],
            "price_per_hour": 35.0,
            "phone": None,
            "opening_hours": {
                "mon": {"open": "06:00", "close": "22:00"},
                "tue": {"open": "06:00", "close": "22:00"},
                "wed": {"open": "06:00", "close": "22:00"},
                "thu": {"open": "06:00", "close": "22:00"},
                "fri": {"open": "06:00", "close": "22:00"},
                "sat": {"open": "08:00", "close": "21:00"},
                "sun": {"open": "08:00", "close": "21:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_4",
            "venue_id": "venue_2",
            "name": "Indoor Basketball — Full Court",
            "sport_type": "Basketball",
            "surface_type": "Hardwood",
            "skill_level": "All levels",
            "status": "open",
            "location": {"lat": 40.7478, "lon": -74.0048},
            "description": "NBA-regulation full-size basketball court with sprung hardwood floor, stadium seating for 200, and a 24-second shot clock.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1504450758481-7338bbe75005?w=800&q=80"},
            ],
            "price_per_hour": 120.0,
            "phone": "+1-212-555-0202",
            "opening_hours": {
                "mon": {"open": "06:00", "close": "23:00"},
                "tue": {"open": "06:00", "close": "23:00"},
                "wed": {"open": "06:00", "close": "23:00"},
                "thu": {"open": "06:00", "close": "23:00"},
                "fri": {"open": "06:00", "close": "22:00"},
                "sat": {"open": "08:00", "close": "22:00"},
                "sun": {"open": "08:00", "close": "21:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_5",
            "venue_id": "venue_2",
            "name": "Soccer 5v5 — Turf",
            "sport_type": "Soccer",
            "surface_type": "Turf",
            "skill_level": "All levels",
            "status": "open",
            "location": {"lat": 40.7479, "lon": -74.0047},
            "description": "FIFA-grade indoor 5-a-side turf pitch with LED floodlights, electronic scoreboards, and enclosed walls for continuous play.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1551958219-acbc608c6377?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1431324155629-1a6deb1dec8d?w=800&q=80"},
            ],
            "price_per_hour": 95.0,
            "phone": "+1-212-555-0202",
            "opening_hours": {
                "mon": {"open": "07:00", "close": "23:00"},
                "tue": {"open": "07:00", "close": "23:00"},
                "wed": {"open": "07:00", "close": "23:00"},
                "thu": {"open": "07:00", "close": "23:00"},
                "fri": {"open": "07:00", "close": "22:00"},
                "sat": {"open": "08:00", "close": "22:00"},
                "sun": {"open": "08:00", "close": "21:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_6",
            "venue_id": "venue_3",
            "name": "Fort Greene — Tennis Court 1",
            "sport_type": "Tennis",
            "surface_type": "Hard",
            "skill_level": "All levels",
            "status": "open",
            "location": {"lat": 40.6894, "lon": -73.9743},
            "description": "Free public hard court in Fort Greene Park. Well-maintained surface with night lighting. First-come, first-served — no reservations needed.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=800&q=80"},
            ],
            "price_per_hour": 0.0,
            "phone": None,
            "opening_hours": {
                "mon": {"open": "06:00", "close": "22:00"},
                "tue": {"open": "06:00", "close": "22:00"},
                "wed": {"open": "06:00", "close": "22:00"},
                "thu": {"open": "06:00", "close": "22:00"},
                "fri": {"open": "06:00", "close": "22:00"},
                "sat": {"open": "07:00", "close": "21:00"},
                "sun": {"open": "07:00", "close": "21:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_7",
            "venue_id": "venue_3",
            "name": "Fort Greene — Basketball Court",
            "sport_type": "Basketball",
            "surface_type": "Asphalt",
            "skill_level": "All levels",
            "status": "open",
            "location": {"lat": 40.6895, "lon": -73.9742},
            "description": "Outdoor full-court basketball with new hoops and freshly painted lines. A Brooklyn classic — bring your own ball.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1546519638-68e109498ffc?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1504450758481-7338bbe75005?w=800&q=80"},
            ],
            "price_per_hour": 0.0,
            "phone": None,
            "opening_hours": {
                "mon": {"open": "06:00", "close": "22:00"},
                "tue": {"open": "06:00", "close": "22:00"},
                "wed": {"open": "06:00", "close": "22:00"},
                "thu": {"open": "06:00", "close": "22:00"},
                "fri": {"open": "06:00", "close": "22:00"},
                "sat": {"open": "07:00", "close": "21:00"},
                "sun": {"open": "07:00", "close": "21:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_8",
            "venue_id": "venue_4",
            "name": "McCarren — Court 1 (Stadium)",
            "sport_type": "Tennis",
            "surface_type": "Hard",
            "skill_level": "Advanced",
            "status": "open",
            "location": {"lat": 40.7197, "lon": -73.9527},
            "description": "Our show court with elevated viewing terrace and pro-level lighting. Home of the McCarren Open tournament series.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1554068865-ebd2f5f47d68?w=800&q=80"},
                {"url": "https://images.unsplash.com/photo-1587280501635-68a0e82cd5ff?w=800&q=80"},
            ],
            "price_per_hour": 45.0,
            "phone": "+1-718-555-0303",
            "opening_hours": {
                "mon": {"open": "07:00", "close": "22:00"},
                "tue": {"open": "07:00", "close": "22:00"},
                "wed": {"open": "07:00", "close": "22:00"},
                "thu": {"open": "07:00", "close": "22:00"},
                "fri": {"open": "07:00", "close": "21:00"},
                "sat": {"open": "08:00", "close": "20:00"},
                "sun": {"open": "08:00", "close": "18:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_9",
            "venue_id": "venue_4",
            "name": "McCarren — Court 3 (Clay)",
            "sport_type": "Tennis",
            "surface_type": "Clay",
            "skill_level": "Intermediate",
            "status": "open",
            "location": {"lat": 40.7198, "lon": -73.9526},
            "description": "Har-Tru clay court — the surface the pros play on. Ideal for developing a strategic all-court game.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1595435934249-5df7ed86e1c0?w=800&q=80"},
            ],
            "price_per_hour": 40.0,
            "phone": None,
            "opening_hours": {
                "mon": {"open": "07:00", "close": "21:00"},
                "tue": {"open": "07:00", "close": "21:00"},
                "wed": {"open": "07:00", "close": "21:00"},
                "thu": {"open": "07:00", "close": "21:00"},
                "fri": {"open": "07:00", "close": "20:00"},
                "sat": {"open": "08:00", "close": "19:00"},
                "sun": {"open": "08:00", "close": "18:00"},
            },
            "booking_slot_minutes": 60,
        },
        {
            "id": "court_10",
            "venue_id": "venue_2",
            "name": "Indoor Tennis — Court 4",
            "sport_type": "Tennis",
            "surface_type": "Hard",
            "skill_level": "Intermediate",
            "status": "maintenance",
            "location": {"lat": 40.7480, "lon": -74.0049},
            "description": "Currently undergoing resurfacing. Expected to reopen next week with brand new acrylic surface.",
            "images": [
                {"url": "https://images.unsplash.com/photo-1622279457486-62dcc4a431d6?w=800&q=80"},
            ],
            "price_per_hour": 50.0,
            "phone": None,
            "opening_hours": {},
            "booking_slot_minutes": 60,
        },
    ]
    for c in courts:
        store.courts[c["id"]] = c

    # ── Sessions ───────────────────────────────────────────────────────
    sessions = [
        {
            "id": "session_1",
            "host_user_id": "user_2",
            "workspace_type": "match",
            "context_id": None,
            "title": "Sunday Tennis Open Play",
            "sport_type": "Tennis",
            "skill_level": "Intermediate",
            "location": {"name": "Court 16 Tennis", "address": "159 1st Ave, New York, NY 10003", "lat": 40.7295, "lon": -73.9862},
            "starts_at": (now + timedelta(days=1, hours=10)).isoformat(),
            "ends_at": (now + timedelta(days=1, hours=12)).isoformat(),
            "capacity": 8,
            "approval_mode": ApprovalMode.auto_accept.value,
            "status": "open",
        },
        {
            "id": "session_2",
            "host_user_id": "user_3",
            "workspace_type": "match",
            "context_id": None,
            "title": "5v5 Pickup Basketball",
            "sport_type": "Basketball",
            "skill_level": "Competitive",
            "location": {"name": "The Chelsea Piers", "address": "Pier 62, W 23rd St, New York, NY 10011", "lat": 40.7478, "lon": -74.0048},
            "starts_at": (now + timedelta(days=2, hours=18)).isoformat(),
            "ends_at": (now + timedelta(days=2, hours=20)).isoformat(),
            "capacity": 10,
            "approval_mode": ApprovalMode.auto_accept.value,
            "status": "open",
        },
        {
            "id": "session_3",
            "host_user_id": "user_4",
            "workspace_type": "class",
            "context_id": None,
            "title": "Adult Tennis Clinic — Forehand & Volley",
            "sport_type": "Tennis",
            "skill_level": "Beginner",
            "location": {"name": "McCarren Park Tennis Center", "address": "780 Lorimer St, Brooklyn, NY 11222", "lat": 40.7197, "lon": -73.9527},
            "starts_at": (now + timedelta(days=3, hours=18)).isoformat(),
            "ends_at": (now + timedelta(days=3, hours=19, minutes=30)).isoformat(),
            "capacity": 6,
            "approval_mode": ApprovalMode.manual_verify.value,
            "status": "open",
        },
    ]
    for s in sessions:
        store.sessions[s["id"]] = s
        store.participants[s["id"]] = []
        store.chats[s["id"]] = {"id": store.next_id("chat"), "session_id": s["id"], "messages": []}

    # Seed test user (user_5) as participant in all sessions
    for s in sessions:
        store.participants[s["id"]].append({
            "id": store.next_id("participant"),
            "session_id": s["id"],
            "user_id": "user_5",
            "participant_role": "attendee",
            "join_status": "accepted",
        })

    # ── Bookings ───────────────────────────────────────────────────────
    tomorrow_10 = (now + timedelta(days=1, hours=10)).isoformat()
    tomorrow_11 = (now + timedelta(days=1, hours=11)).isoformat()
    tomorrow_14 = (now + timedelta(days=1, hours=14)).isoformat()
    tomorrow_15 = (now + timedelta(days=1, hours=15)).isoformat()
    day_after_9 = (now + timedelta(days=2, hours=9)).isoformat()
    day_after_10 = (now + timedelta(days=2, hours=10)).isoformat()

    bookings = [
        {
            "id": "booking_1",
            "court_id": "court_1",
            "user_id": "user_2",
            "start_time": tomorrow_10,
            "end_time": tomorrow_11,
            "status": BookingStatus.confirmed,
            "created_at": (now - timedelta(hours=5)).isoformat(),
        },
        {
            "id": "booking_2",
            "court_id": "court_8",
            "user_id": "user_3",
            "start_time": tomorrow_14,
            "end_time": tomorrow_15,
            "status": BookingStatus.confirmed,
            "created_at": (now - timedelta(hours=3)).isoformat(),
        },
        {
            "id": "booking_3",
            "court_id": "court_4",
            "user_id": "user_5",
            "start_time": day_after_9,
            "end_time": day_after_10,
            "status": BookingStatus.pending,
            "created_at": (now - timedelta(hours=1)).isoformat(),
        },
    ]
    for b in bookings:
        store.bookings[b["id"]] = b

    # ── Court Reviews ──────────────────────────────────────────────────
    from app.models.entities import CourtReview

    reviews = [
        CourtReview(
            id="court_review_1",
            court_id="court_1",
            user_id="user_2",
            booking_id="booking_1",
            rating=5,
            comment="Amazing indoor court. The surface is pristine and the lighting is tournament-quality. Best tennis experience in Manhattan.",
            created_at=(now - timedelta(hours=4)).isoformat(),
        ),
        CourtReview(
            id="court_review_2",
            court_id="court_8",
            user_id="user_3",
            booking_id="booking_2",
            rating=4,
            comment="Great show court with a nice atmosphere. The viewing terrace is a cool touch. Slightly pricey but worth it for the experience.",
            created_at=(now - timedelta(hours=2)).isoformat(),
        ),
    ]
    for r in reviews:
        store.court_reviews[r.court_id].append(r.model_dump())

    # ── Workspaces ─────────────────────────────────────────────────────
    workspaces = [
        {
            "id": "workspace_1",
            "owner_user_id": "user_4",
            "workspace_type": "coach",
            "name": "Emma Tennis Academy",
            "description": "Private and group tennis lessons for all ages and skill levels.",
            "status": "active",
        },
    ]
    for w in workspaces:
        store.workspaces[w["id"]] = w

    # ── Court Posts ────────────────────────────────────────────────────
    from app.models.entities import CourtPost

    posts = [
        CourtPost(
            id="court_post_1",
            court_id="court_1",
            author_user_id="user_1",
            title="New LED Lighting Installed",
            body="We've upgraded Center Court with brand new tournament-grade LED lighting. Come experience the difference — evening sessions are now brighter than ever.",
            image_url=None,
            published_at=(now - timedelta(days=2)).isoformat(),
        ),
        CourtPost(
            id="court_post_2",
            court_id="court_4",
            author_user_id="user_1",
            title="Friday Night Basketball League",
            body="Starting next month — 5v5 teams, 8-week season. Registration open at the front desk. $50/player for the full season.",
            image_url=None,
            published_at=(now - timedelta(days=1)).isoformat(),
        ),
        CourtPost(
            id="court_post_3",
            court_id="court_8",
            author_user_id="user_1",
            title="McCarren Open 2026 — Registration Open",
            body="Annual tournament is back! Singles and doubles divisions. USTA-rated players welcome. Early bird discount ends next Friday.",
            image_url=None,
            published_at=(now - timedelta(hours=12)).isoformat(),
        ),
    ]
    for p in posts:
        store.court_posts[p.court_id].append(p.model_dump())
