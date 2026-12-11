"""Zones, the task catalogue and user preferences."""
from fastapi import APIRouter, HTTPException, Query
from sqlalchemy import select

from app.api.deps import CurrentUser, SessionDep
from app.models import Preferences, Task, Zone
from app.schemas import PreferencesIO, TaskOut, ZoneOut, ZoneUpdate

router = APIRouter(tags=["catalogue"])


@router.get("/zones", response_model=list[ZoneOut])
async def list_zones(user: CurrentUser, session: SessionDep):
    rows = await session.scalars(
        select(Zone).where(Zone.user_id == user.id).order_by(Zone.priority, Zone.name)
    )
    return [ZoneOut.model_validate(z) for z in rows]


@router.patch("/zones/{zone_key}", response_model=ZoneOut)
async def update_zone(
    zone_key: str,
    body: ZoneUpdate,
    user: CurrentUser,
    session: SessionDep,
):
    zone = await session.scalar(
        select(Zone).where(Zone.user_id == user.id, Zone.zone_key == zone_key)
    )
    if zone is None:
        raise HTTPException(404, "Zone not found")
    for field, value in body.model_dump(exclude_none=True).items():
        setattr(zone, field, value)
    await session.commit()
    await session.refresh(zone)
    return ZoneOut.model_validate(zone)


@router.get("/tasks", response_model=list[TaskOut])
async def list_tasks(
    _: CurrentUser,
    session: SessionDep,
    category: str | None = Query(default=None),
    zone: str | None = Query(default=None),
):
    stmt = select(Task)
    if category:
        stmt = stmt.where(Task.category == category)
    if zone:
        stmt = stmt.where(Task.zone_key == zone)
    rows = await session.scalars(stmt.order_by(Task.zone_key, Task.minutes))
    return [TaskOut.model_validate(t) for t in rows]


@router.get("/preferences", response_model=PreferencesIO)
async def get_preferences(user: CurrentUser, session: SessionDep):
    prefs = await session.get(Preferences, user.id)
    if prefs is None:
        raise HTTPException(404, "Preferences not set")
    return PreferencesIO.model_validate(prefs)


@router.put("/preferences", response_model=PreferencesIO)
async def put_preferences(body: PreferencesIO, user: CurrentUser, session: SessionDep):
    prefs = await session.get(Preferences, user.id)
    if prefs is None:
        prefs = Preferences(user_id=user.id)
        session.add(prefs)
    for field, value in body.model_dump().items():
        setattr(prefs, field, value)
    await session.commit()
    await session.refresh(prefs)
    return PreferencesIO.model_validate(prefs)
