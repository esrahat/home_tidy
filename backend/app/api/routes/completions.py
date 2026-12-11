"""Recording completed tasks.

Completing a task is the only write that changes how the app behaves: it
refreshes the zone, feeds the cooldown rules, and triggers the automation
webhook.
"""
from datetime import datetime, timezone

from fastapi import APIRouter, BackgroundTasks, HTTPException, Query
from sqlalchemy import select

from app.api.deps import CurrentUser, SessionDep
from app.db.session import SessionLocal
from app.models import Task, TaskCompletion, Zone
from app.schemas import CompletionIn, CompletionOut
from app.services.webhooks import send_completion_webhook

router = APIRouter(prefix="/completions", tags=["completions"])


@router.get("", response_model=list[CompletionOut])
async def list_completions(
    user: CurrentUser,
    session: SessionDep,
    limit: int = Query(default=100, le=500),
):
    rows = await session.scalars(
        select(TaskCompletion)
        .where(TaskCompletion.user_id == user.id)
        .order_by(TaskCompletion.completed_at.desc())
        .limit(limit)
    )
    return [CompletionOut.model_validate(c) for c in rows]


@router.post("", response_model=CompletionOut, status_code=201)
async def record_completion(
    body: CompletionIn,
    background: BackgroundTasks,
    user: CurrentUser,
    session: SessionDep,
):
    task = await session.get(Task, body.task_id)
    if task is None:
        raise HTTPException(404, "Unknown task")

    completed_at = body.completed_at or datetime.now(timezone.utc)
    completion = TaskCompletion(
        user_id=user.id,
        task_id=task.id,
        zone_key=task.zone_key,
        completed_at=completed_at,
        actual_minutes=body.actual_minutes or task.minutes,
    )
    session.add(completion)

    # Doing a task makes its zone fresher again, capped at 100.
    zone = await session.scalar(
        select(Zone).where(Zone.user_id == user.id, Zone.zone_key == task.zone_key)
    )
    if zone is not None:
        zone.status_score = min(100.0, zone.status_score + task.impact_score)
        zone.last_completed_at = completed_at

    await session.commit()
    await session.refresh(completion)

    background.add_task(
        _deliver_webhook,
        user.id,
        {
            "userId": user.id,
            "taskId": task.id,
            "taskTitle": task.title,
            "zoneId": task.zone_key,
            "minutes": completion.actual_minutes,
            "completedAt": completed_at.isoformat(),
        },
    )
    return CompletionOut.model_validate(completion)


async def _deliver_webhook(user_id: str, payload: dict) -> None:
    """Runs after the response is sent, on its own session."""
    async with SessionLocal() as session:
        await send_completion_webhook(session, user_id, payload)
