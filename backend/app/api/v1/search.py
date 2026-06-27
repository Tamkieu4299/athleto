from fastapi import APIRouter, Depends

from app.api.v1.schemas import SearchRequest, SearchResult
from app.services.search_sync_service import SearchSyncService

router = APIRouter(prefix="/search", tags=["search"])
service = SearchSyncService()


@router.get("", response_model=list[SearchResult])
def search(params: SearchRequest = Depends()):
    return service.search(params.lat, params.lon, params.radius_km, params.sport, params.level)
