"""The recommendation endpoints — the reason this API exists.

The matching rules used to live only in the Dart client. Running them here
means a phone, the web app and a scheduled digest all get the same answer.
The work itself lives in `app.services.recommender`; these handlers only
translate it to JSON.
"""
from fastapi import APIRouter, Query

from app.api.deps import CurrentUser, SessionDep
from app.schemas import RecommendationOut, TaskOut
from app.services.recommender import recommend_alternatives, recommend_next

router = APIRouter(prefix="/recommendations", tags=["recommendations"])


@router.get("/next", response_model=RecommendationOut)
async def next_task(
    user: CurrentUser,
    session: SessionDep,
    window: str | None = Query(default=None),
):
    result, task_row = await recommend_next(session, user, window=window)
    return RecommendationOut(
        task=TaskOut.model_validate(task_row) if task_row is not None else None,
        reason=result.reason,
        window=result.window,
        energy=result.energy,
        score=result.score,
    )


@router.get("/alternatives", response_model=list[TaskOut])
async def alternative_tasks(
    user: CurrentUser,
    session: SessionDep,
    exclude: str = Query(...),
    limit: int = Query(default=3, le=10),
):
    picks = await recommend_alternatives(
        session, user, exclude_task_id=exclude, limit=limit
    )
    return [TaskOut.model_validate(t) for t in picks]
