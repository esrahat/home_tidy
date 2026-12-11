"""Recording and reading completed tasks."""
from __future__ import annotations

from datetime import datetime

from pydantic import Field

from app.schemas.base import CamelModel


class CompletionIn(CamelModel):
    task_id: str
    actual_minutes: int = 0
    completed_at: datetime | None = None


class CompletionOut(CamelModel):
    id: str
    task_id: str
    zone_id: str = Field(validation_alias="zone_key")
    completed_at: datetime
    actual_minutes: int
