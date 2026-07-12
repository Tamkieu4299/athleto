from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import NotificationsListResponse, RegisterFCMTokenRequest
from app.services.notification_service import NotificationService

router = APIRouter(prefix="/notifications", tags=["notifications"])
service = NotificationService()


@router.post("/register")
def register_fcm_token(payload: RegisterFCMTokenRequest, current_user: dict = Depends(get_current_user)):
    return service.register_fcm_token(current_user["user_id"], payload.fcm_token)


@router.get("", response_model=NotificationsListResponse)
def list_notifications(unread_only: bool = False, limit: int = 50, current_user: dict = Depends(get_current_user)):
    return service.list_notifications(current_user["user_id"], unread_only=unread_only, limit=limit)


@router.put("/{notification_id}/read")
def mark_read(notification_id: str, current_user: dict = Depends(get_current_user)):
    return service.mark_read(current_user["user_id"], notification_id)


@router.put("/read-all")
def mark_all_read(current_user: dict = Depends(get_current_user)):
    return service.mark_all_read(current_user["user_id"])
