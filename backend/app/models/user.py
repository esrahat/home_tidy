"""The account itself. Everything user-owned cascades from here."""
from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING

from sqlalchemy import DateTime, String
from sqlalchemy.orm import Mapped, mapped_column, relationship

from app.db.base import Base
from app.models.common import new_uuid, utcnow

if TYPE_CHECKING:
    from app.models.completion import TaskCompletion
    from app.models.preferences import Preferences
    from app.models.zone import Zone


class User(Base):
    __tablename__ = "users"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=new_uuid)
    email: Mapped[str] = mapped_column(String(320), unique=True, index=True)
    password_hash: Mapped[str] = mapped_column(String(255))
    display_name: Mapped[str] = mapped_column(String(120), default="")
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), default=utcnow)

    zones: Mapped[list[Zone]] = relationship(
        back_populates="user", cascade="all, delete-orphan"
    )
    completions: Mapped[list[TaskCompletion]] = relationship(
        back_populates="user", cascade="all, delete-orphan"
    )
    preferences: Mapped[Preferences | None] = relationship(
        back_populates="user", cascade="all, delete-orphan", uselist=False
    )
