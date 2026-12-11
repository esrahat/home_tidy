"""Zones, the task catalogue and user preferences."""
from __future__ import annotations

from datetime import datetime

from pydantic import Field

from app.schemas.base import CamelModel


class ZoneOut(CamelModel):
    id: str = Field(validation_alias="zone_key")
    name: str
    priority: int
    status_score: float
    last_completed_at: datetime | None
    typical_decay_per_day: float


class ZoneUpdate(CamelModel):
    priority: int | None = None
    status_score: float | None = None
    typical_decay_per_day: float | None = None


class TaskOut(CamelModel):
    id: str
    title: str
    zone_id: str = Field(validation_alias="zone_key")
    minutes: int
    energy: str
    type: str
    steps: list[str]
    tags: list[str]
    impact_score: float
    cooldown_hours: int
    category: str
    frequency: str
    pro_notes: list[str]
    tool_ids: list[str]
    level: str


class PreferencesIO(CamelModel):
    selected_windows: list[str] = Field(default_factory=list)
    energy_by_window: dict[str, str] = Field(default_factory=dict)
    preferred_minutes_min: int = 2
    preferred_minutes_max: int = 20
    priority_zones: list[str] = Field(default_factory=list)
    has_kids: bool = False
    has_pets: bool = False
    mess_baseline: str = "medium"
    notifications_enabled: bool = True
    mode: str = "fresh"
