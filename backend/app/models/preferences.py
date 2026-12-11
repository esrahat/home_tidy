"""Per-user settings that shape the recommendation."""
from __future__ import annotations

from typing import TYPE_CHECKING

from sqlalchemy import Boolean, ForeignKey, Integer, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base
from app.models.common import JsonCol

if TYPE_CHECKING:
    from app.models.user import User


class Preferences(Base):
    __tablename__ = "preferences"

    user_id: Mapped[str] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), primary_key=True
    )
    selected_windows: Mapped[list] = mapped_column(JsonCol, default=list)
    energy_by_window: Mapped[dict] = mapped_column(JsonCol, default=dict)
    preferred_minutes_min: Mapped[int] = mapped_column(Integer, default=2)
    preferred_minutes_max: Mapped[int] = mapped_column(Integer, default=20)
    priority_zones: Mapped[list] = mapped_column(JsonCol, default=list)
    has_kids: Mapped[bool] = mapped_column(Boolean, default=False)
    has_pets: Mapped[bool] = mapped_column(Boolean, default=False)
    mess_baseline: Mapped[str] = mapped_column(String(16), default="medium")
    notifications_enabled: Mapped[bool] = mapped_column(Boolean, default=True)
    mode: Mapped[str] = mapped_column(String(16), default="fresh")

    user: Mapped[User] = relationship(back_populates="preferences")
