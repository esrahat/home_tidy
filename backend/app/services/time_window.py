"""Time-of-day windows. Mirrors lib/utils/time_window.dart."""
from __future__ import annotations

from datetime import datetime

MORNING = "morning"
MIDDAY = "midday"
AFTER_WORK = "after_work"
EVENING = "evening"
BEFORE_SLEEP = "before_sleep"

ALL_WINDOWS = [MORNING, MIDDAY, AFTER_WORK, EVENING, BEFORE_SLEEP]


def current_window(now: datetime | None = None) -> str:
    hour = (now or datetime.now()).hour
    if 5 <= hour < 9:
        return MORNING
    if 9 <= hour < 17:
        return MIDDAY
    if 17 <= hour < 20:
        return AFTER_WORK
    if 20 <= hour < 23:
        return EVENING
    return BEFORE_SLEEP


def display_name(window: str) -> str:
    return {
        MORNING: "Morning",
        MIDDAY: "Midday",
        AFTER_WORK: "After Work",
        EVENING: "Evening",
        BEFORE_SLEEP: "Before Sleep",
    }.get(window, window)
