from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.v1.router import api_router
from app.core.logging import configure_logging
from app.services.auth_service import AuthService
from app.services.seed import seed_data


@asynccontextmanager
async def lifespan(_app: FastAPI):
    configure_logging()
    AuthService().seed_admin()
    seed_data()
    yield


app = FastAPI(title="Sports Social Ecosystem", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.include_router(api_router)


@app.get("/health")
def health():
    return {"status": "ok"}
