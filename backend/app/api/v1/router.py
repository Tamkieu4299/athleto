from fastapi import APIRouter

from app.api.v1 import (
    auth,
    bookings,
    classes,
    club,
    courts,
    dashboard,
    manager,
    media,
    notifications,
    profiles,
    reviews,
    search,
    sessions,
    transactions,
    users,
    venues,
    workspaces,
)

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(auth.router)
api_router.include_router(club.router)
api_router.include_router(profiles.router)
api_router.include_router(media.router)
api_router.include_router(sessions.router)
api_router.include_router(search.router)
api_router.include_router(venues.router)
api_router.include_router(courts.router)
api_router.include_router(bookings.router)
api_router.include_router(workspaces.router)
api_router.include_router(classes.router)
api_router.include_router(reviews.router)
api_router.include_router(dashboard.router)
api_router.include_router(transactions.router)
api_router.include_router(manager.router)
api_router.include_router(notifications.router)
api_router.include_router(users.router)
