from fastapi import APIRouter

from app.api.v1 import auth, club, profiles

api_router = APIRouter(prefix="/api/v1")
api_router.include_router(auth.router)
api_router.include_router(club.router)
api_router.include_router(profiles.router)