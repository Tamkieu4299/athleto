from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import SearchRequest, SearchResult
from app.services.search_sync_service import SearchSyncService

router = APIRouter(prefix="/search", tags=["search"])
service = SearchSyncService()


@router.get("", response_model=list[SearchResult])
def search(params: SearchRequest = Depends(), current_user: dict = Depends(get_current_user)):
    return service.search(
        params.lat,
        params.lon,
        params.radius_km,
        params.sport,
        params.level,
        surface=params.surface,
        min_price=params.min_price,
        max_price=params.max_price,
        open_now=params.open_now,
    )
