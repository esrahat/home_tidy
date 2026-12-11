"""Liveness and readiness."""
from fastapi import APIRouter
from sqlalchemy import text

from app.api.deps import SessionDep
from app.core.config import get_settings
from app.schemas import HealthOut

router = APIRouter(tags=["meta"])


@router.get("/health", response_model=HealthOut)
async def health(session: SessionDep):
    try:
        await session.execute(text("SELECT 1"))
        database = "up"
    except Exception:  # noqa: BLE001 - any failure means "not ready"
        database = "down"
    settings = get_settings()
    return HealthOut(
        status="ok", environment=settings.environment, database=database
    )
