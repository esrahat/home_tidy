"""A read-only GraphQL view over the same data.

REST stays the write path; GraphQL exists so a client can fetch exactly the
shape it needs — a dashboard asking for zones with only their freshness, for
example — in a single round trip.
"""
from __future__ import annotations

import strawberry
from sqlalchemy import select

from app.db.session import SessionLocal
from app.graphql.types import CompletionType, TaskType, ZoneType
from app.models import Task, TaskCompletion, Zone


@strawberry.type
class Query:
    @strawberry.field
    async def zones(self, info) -> list[ZoneType]:
        user = info.context["user"]
        async with SessionLocal() as session:
            rows = await session.scalars(
                select(Zone).where(Zone.user_id == user.id).order_by(Zone.priority)
            )
            return [
                ZoneType(
                    id=z.zone_key,
                    name=z.name,
                    priority=z.priority,
                    status_score=z.status_score,
                    typical_decay_per_day=z.typical_decay_per_day,
                )
                for z in rows
            ]

    @strawberry.field
    async def tasks(self, info, category: str | None = None) -> list[TaskType]:
        async with SessionLocal() as session:
            stmt = select(Task)
            if category:
                stmt = stmt.where(Task.category == category)
            rows = await session.scalars(stmt)
            return [
                TaskType(
                    id=t.id,
                    title=t.title,
                    zone_id=t.zone_key,
                    minutes=t.minutes,
                    energy=t.energy,
                    category=t.category,
                    impact_score=t.impact_score,
                )
                for t in rows
            ]

    @strawberry.field
    async def completions(self, info, limit: int = 50) -> list[CompletionType]:
        user = info.context["user"]
        async with SessionLocal() as session:
            rows = await session.scalars(
                select(TaskCompletion)
                .where(TaskCompletion.user_id == user.id)
                .order_by(TaskCompletion.completed_at.desc())
                .limit(limit)
            )
            return [
                CompletionType(
                    id=c.id,
                    task_id=c.task_id,
                    zone_id=c.zone_key,
                    actual_minutes=c.actual_minutes,
                    completed_at=c.completed_at.isoformat(),
                )
                for c in rows
            ]


schema = strawberry.Schema(query=Query)
