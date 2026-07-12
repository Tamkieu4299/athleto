from fastapi import APIRouter

from app.api.v1.schemas import AuthResponse, LoginRequest, RegisterRequest
from app.services.auth_service import AuthService

router = APIRouter(prefix="/auth", tags=["auth"])
service = AuthService()


@router.post("/register", response_model=AuthResponse)
def register(payload: RegisterRequest):
    return service.register(payload.email, payload.password, payload.phone_number, payload.display_name, role=payload.role.value if payload.role else None)


@router.post("/login", response_model=AuthResponse)
def login(payload: LoginRequest):
    return service.login(payload.email, payload.password)
