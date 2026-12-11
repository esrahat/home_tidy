"""GraphQL object types.

Field names mirror the REST payloads so a client can switch between the two
without relearning the shape.
"""
from __future__ import annotations

import strawberry


@strawberry.type
class ZoneType:
    id: str
    name: str
    priority: int
    status_score: float
    typical_decay_per_day: float


@strawberry.type
class TaskType:
    id: str
    title: str
    zone_id: str
    minutes: int
    energy: str
    category: str
    impact_score: float


@strawberry.type
class CompletionType:
    id: str
    task_id: str
    zone_id: str
    actual_minutes: int
    completed_at: str
