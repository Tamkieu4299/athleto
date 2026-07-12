from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user, require_role
from app.api.v1.schemas import WorkspaceCreateRequest, WorkspaceResponse
from app.services.workspace_service import WorkspaceService

router = APIRouter(prefix="/workspaces", tags=["workspaces"])
service = WorkspaceService()


@router.post("", response_model=WorkspaceResponse)
def create_workspace(payload: WorkspaceCreateRequest, current_user: dict = Depends(require_role("admin", "coach", "venue_owner", "court_manager"))):
    return service.create_workspace(current_user["user_id"], payload.model_dump())


@router.get("", response_model=list[WorkspaceResponse])
def list_workspaces(current_user: dict = Depends(get_current_user)):
    return service.list_workspaces()
