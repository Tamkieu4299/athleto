from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import (
    AcceptedResponse,
    ChatMessageResponse,
    ChatThreadResponse,
    SendMessageRequest,
    SessionCreateRequest,
    SessionResponse,
)
from app.services.chat_service import ChatService
from app.services.session_service import SessionService

router = APIRouter(prefix="/sessions", tags=["sessions"])
service = SessionService()
chat_service = ChatService()


@router.post("", response_model=SessionResponse)
def create_session(payload: SessionCreateRequest, current_user: dict = Depends(get_current_user)):
    return service.create_session(current_user["user_id"], payload.model_dump())


@router.post("/{session_id}/join", response_model=AcceptedResponse, status_code=202)
async def join_session(session_id: str, current_user: dict = Depends(get_current_user)):
    return await service.join_session(session_id, current_user["user_id"])


@router.get("", response_model=list[SessionResponse])
def list_sessions(current_user: dict = Depends(get_current_user)):
    return service.list_sessions()


@router.get("/{session_id}", response_model=SessionResponse)
def get_session(session_id: str):
    return service.session_payload(session_id)


@router.get("/{session_id}/chat", response_model=ChatThreadResponse)
def get_chat(session_id: str):
    return chat_service.get_thread(session_id)


@router.post("/{session_id}/chat", response_model=ChatMessageResponse)
def send_message(session_id: str, payload: SendMessageRequest, current_user: dict = Depends(get_current_user)):
    return chat_service.post_message(session_id, current_user["user_id"], payload.message_text, payload.media_url)
