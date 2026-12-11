"""Rooms and areas, tracked per user because freshness is personal."""
from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING

from sqlalchemy import DateTime, Float, ForeignKey, Integer, String, UniqueConstraint
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base
from app.models.common import new_uuid

if TYPE_CHECKING:
    from app.models.user import User


class Zone(Base):
    __tablename__ = "zones"
    __table_args__ = (UniqueConstraint("user_id", "zone_key", name="uq_zone_per_user"),)

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    user_id: Mapped[str] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    zone_key: Mapped[str] = mapped_column(String(64), index=True)
    name: Mapped[str] = mapped_column(String(120))
    priority: Mapped[int] = mapped_column(Integer, default=2)
    status_score: Mapped[float] = mapped_column(Float, default=100.0)
    last_completed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    typical_decay_per_day: Mapped[float] = mapped_column(Float, default=10.0)

    user: Mapped[User] = relationship(back_populates="zones")
