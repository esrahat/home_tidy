"""The task catalogue. Shared by every user, so it has no user_id."""
from __future__ import annotations

from sqlalchemy import Float, Integer, String
from sqlalchemy.orm import Mapped, mapped_column

from app.db.base import Base
from app.models.common import JsonCol


class Task(Base):
    __tablename__ = "tasks"

    id: Mapped[str] = mapped_column(String(64), primary_key=True)
    title: Mapped[str] = mapped_column(String(200))
    zone_key: Mapped[str] = mapped_column(String(64), index=True)
    minutes: Mapped[int] = mapped_column(Integer)
    energy: Mapped[str] = mapped_column(String(16), index=True)
    type: Mapped[str] = mapped_column(String(40), default="general")
    steps: Mapped[list] = mapped_column(JsonCol, default=list)
    tags: Mapped[list] = mapped_column(JsonCol, default=list)
    impact_score: Mapped[float] = mapped_column(Float, default=20.0)
    cooldown_hours: Mapped[int] = mapped_column(Integer, default=24)
    category: Mapped[str] = mapped_column(String(16), default="fresh", index=True)
    frequency: Mapped[str] = mapped_column(String(16), default="as_needed")
    pro_notes: Mapped[list] = mapped_column(JsonCol, default=list)
    tool_ids: Mapped[list] = mapped_column(JsonCol, default=list)
    level: Mapped[str] = mapped_column(String(16), default="core")
