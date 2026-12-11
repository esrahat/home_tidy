"""Turns database rows into matcher inputs and back.

`app.services.matcher` is deliberately pure — plain dataclasses in, a result
out — so it can be unit-tested without a database. This module is the bridge:
it loads a user's zones, the catalogue and their recent history, hands them to
the matcher, and returns the chosen ORM rows.
"""
from __future__ import annotations

from dataclasses import dataclass

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.db.seed import DEFAULT_PREFERENCES
from app.models import Preferences, Task, TaskCompletion, User, Zone
from app.services.matcher import (
    CompletionRecord,
    MatchPreferences,
    Recommendation,
    TaskSpec,
    ZoneState,
    alternatives,
    find_best_task,
)

# How much history the cooldown rules need. Anything older cannot still be
# resting, so there is no point loading it.
_HISTORY_LIMIT = 300


@dataclass
class MatchContext:
    """Everything the matcher needs, plus the rows to serialise afterwards."""

    tasks: list[TaskSpec]
    zones: list[ZoneState]
    preferences: MatchPreferences
    completions: list[CompletionRecord]
    tasks_by_id: dict[str, Task]


async def load_context(session: AsyncSession, user: User) -> MatchContext:
    zones = list(await session.scalars(select(Zone).where(Zone.user_id == user.id)))
    tasks = list(await session.scalars(select(Task)))
    completions = list(
        await session.scalars(
            select(TaskCompletion)
            .where(TaskCompletion.user_id == user.id)
            .order_by(TaskCompletion.completed_at.desc())
            .limit(_HISTORY_LIMIT)
        )
    )
    prefs = await session.get(Preferences, user.id)

    return MatchContext(
        tasks=[
            TaskSpec(
                id=t.id,
                title=t.title,
                zone_key=t.zone_key,
                minutes=t.minutes,
                energy=t.energy,
                impact_score=t.impact_score,
                cooldown_hours=t.cooldown_hours,
                category=t.category,
                tags=list(t.tags or []),
            )
            for t in tasks
        ],
        zones=[
            ZoneState(
                zone_key=z.zone_key,
                name=z.name,
                priority=z.priority,
                status_score=z.status_score,
                typical_decay_per_day=z.typical_decay_per_day,
                last_completed_at=z.last_completed_at,
            )
            for z in zones
        ],
        preferences=_match_preferences(prefs),
        completions=[
            CompletionRecord(task_id=c.task_id, completed_at=c.completed_at)
            for c in completions
        ],
        tasks_by_id={t.id: t for t in tasks},
    )


def _match_preferences(prefs: Preferences | None) -> MatchPreferences:
    """Falls back to the shipped defaults for an account with none set yet."""

    def pick(field: str):
        if prefs is not None:
            return getattr(prefs, field)
        return DEFAULT_PREFERENCES[field]

    return MatchPreferences(
        selected_windows=list(pick("selected_windows")),
        energy_by_window=dict(pick("energy_by_window")),
        preferred_minutes_min=pick("preferred_minutes_min"),
        preferred_minutes_max=pick("preferred_minutes_max"),
        priority_zones=list(pick("priority_zones")),
        mode=pick("mode"),
    )


async def recommend_next(
    session: AsyncSession, user: User, window: str | None = None
) -> tuple[Recommendation, Task | None]:
    """The best task for this user right now, with the ORM row to serialise."""
    ctx = await load_context(session, user)
    result = find_best_task(
        ctx.tasks, ctx.zones, ctx.preferences, ctx.completions, window=window
    )
    row = ctx.tasks_by_id[result.task.id] if result.task else None
    return result, row


async def recommend_alternatives(
    session: AsyncSession, user: User, exclude_task_id: str, limit: int = 3
) -> list[Task]:
    """Other tasks worth doing instead of the one on screen."""
    ctx = await load_context(session, user)
    picks = alternatives(
        ctx.tasks, ctx.preferences, exclude_task_id=exclude_task_id, limit=limit
    )
    return [ctx.tasks_by_id[p.id] for p in picks]
