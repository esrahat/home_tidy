"""Outgoing webhooks.

When a task is completed the API announces it to a configured URL. That URL is
the Google Apps Script web app in automation/, which appends the row to a
Google Sheet — the automation half of the system, kept out of the request path
so a slow or broken endpoint never fails the user's completion.
"""
from __future__ import annotations

import logging

import httpx
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import get_settings
from app.models import WebhookDelivery

log = logging.getLogger(__name__)


async def send_completion_webhook(
    session: AsyncSession, user_id: str, payload: dict
) -> None:
    """Fire-and-record. Called from a background task, never inline."""
    settings = get_settings()
    url = settings.completion_webhook_url
    if not url:
        return

    delivery = WebhookDelivery(
        user_id=user_id, event="task.completed", target_url=url
    )
    try:
        envelope: dict = {"event": "task.completed", "data": payload}
        if settings.webhook_shared_secret:
            envelope["secret"] = settings.webhook_shared_secret
        async with httpx.AsyncClient(timeout=settings.webhook_timeout_seconds) as client:
            response = await client.post(url, json=envelope)
        delivery.status_code = response.status_code
        if response.status_code >= 400:
            delivery.error = response.text[:500]
    except Exception as exc:  # noqa: BLE001 - any failure is recorded, not raised
        delivery.error = str(exc)[:500]
        log.warning("completion webhook failed: %s", exc)

    session.add(delivery)
    await session.commit()
