"""What the matcher hands back."""
from __future__ import annotations

from app.schemas.base import CamelModel
from app.schemas.catalogue import TaskOut


class RecommendationOut(CamelModel):
    task: TaskOut | None
    reason: str
    window: str
    energy: str
    score: float | None = None
