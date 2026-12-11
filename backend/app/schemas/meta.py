"""Service metadata."""
from __future__ import annotations

from app.schemas.base import CamelModel


class HealthOut(CamelModel):
    status: str
    environment: str
    database: str
