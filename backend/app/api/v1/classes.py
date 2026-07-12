from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user, require_role
from app.api.v1.schemas import ClassCreateRequest, ClassResponse
from app.services.class_service import ClassService

router = APIRouter(prefix="/classes", tags=["classes"])
service = ClassService()


@router.post("", response_model=ClassResponse)
def create_class(payload: ClassCreateRequest, current_user: dict = Depends(require_role("admin", "coach"))):
    data = payload.model_dump()
    workspace_id = data.pop("workspace_id")
    return service.create_class(workspace_id, current_user["user_id"], data)


@router.get("", response_model=list[ClassResponse])
def list_classes(current_user: dict = Depends(get_current_user)):
    return service.list_classes()
