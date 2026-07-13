from fastapi import APIRouter, Depends

from app.api.deps.auth import get_current_user
from app.api.v1.schemas import (
    AcceptedResponse,
    ChatMessageResponse,
    ChatThreadResponse,
    ParticipantStatusUpdateRequest,
    SendMessageRequest,
    SessionCreateRequest,
    SessionParticipantsResponse,
    SessionPostCreateRequest,
    SessionPostResponse,
    SessionReviewCreateRequest,
    SessionReviewResponse,
    SessionParticipantResponse,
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


@router.delete("/{session_id}/participants/{user_id}", status_code=200)
async def leave_session(session_id: str, user_id: str, current_user: dict = Depends(get_current_user)):
    if current_user["user_id"] != user_id:
        from app.core.exceptions import ForbiddenError
        raise ForbiddenError("You can only remove yourself from a session")
    return await service.leave_session(session_id, user_id)


@router.get("/my", response_model=list[dict])
def my_sessions(current_user: dict = Depends(get_current_user)):
    return service.my_sessions(current_user["user_id"])


@router.get("/hosted", response_model=list[dict])
def hosted_sessions(current_user: dict = Depends(get_current_user)):
    return service.hosted_sessions(current_user["user_id"])


@router.put("/{session_id}/participants/{user_id}/status", response_model=SessionParticipantResponse)
def update_participant_status(
    session_id: str,
    user_id: str,
    payload: ParticipantStatusUpdateRequest,
    current_user: dict = Depends(get_current_user),
):
    return service.update_participant_status(session_id, user_id, payload.status, current_user["user_id"])


@router.get("/{session_id}/participants")
def get_participants(session_id: str, current_user: dict = Depends(get_current_user)):
    return service.get_participants_with_details(session_id)


@router.get("/{session_id}/posts", response_model=list[SessionPostResponse])
def list_session_posts(session_id: str):
    return service.list_session_posts(session_id)


@router.post("/{session_id}/posts", response_model=SessionPostResponse, status_code=201)
def create_session_post(session_id: str, payload: SessionPostCreateRequest, current_user: dict = Depends(get_current_user)):
    return service.create_session_post(session_id, current_user["user_id"], payload.model_dump())


@router.get("/{session_id}/reviews", response_model=list[SessionReviewResponse])
def list_session_reviews(session_id: str):
    return service.list_session_reviews(session_id)


@router.post("/{session_id}/reviews", response_model=SessionReviewResponse, status_code=201)
def create_session_review(session_id: str, payload: SessionReviewCreateRequest, current_user: dict = Depends(get_current_user)):
    return service.create_session_review(session_id, current_user["user_id"], payload.model_dump())


@router.get("", response_model=list[SessionResponse])
def list_sessions(current_user: dict = Depends(get_current_user)):
    return service.list_sessions()


@router.get("/{session_id}", response_model=SessionResponse)
def get_session(session_id: str, current_user: dict = Depends(get_current_user)):
    return service.session_payload(session_id)


@router.get("/{session_id}/chat", response_model=ChatThreadResponse)
def get_chat(session_id: str, current_user: dict = Depends(get_current_user)):
    return chat_service.get_thread(session_id)


@router.post("/{session_id}/chat", response_model=ChatMessageResponse)
def send_message(session_id: str, payload: SendMessageRequest, current_user: dict = Depends(get_current_user)):
    return chat_service.post_message(session_id, current_user["user_id"], payload.message_text, payload.media_url)
