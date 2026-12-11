"""Task recommendation.

A faithful port of lib/services/task_matcher.dart, moved server-side so the
same recommendation is produced for a user on any device — phone, web or an
automated digest — instead of each client computing its own.

Pure functions over plain dataclasses: no database and no framework, which is
what makes it directly unit-testable.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from datetime import datetime, timezone

from app.services.time_window import current_window


@dataclass(frozen=True)
class ZoneState:
    zone_key: str
    name: str
    priority: int
    status_score: float
    typical_decay_per_day: float
    last_completed_at: datetime | None = None

    def current_freshness(self, now: datetime) -> float:
        """Freshness decays with the days since the zone was last done."""
        if self.last_completed_at is None:
            return 0.0
        last = self.last_completed_at
        if last.tzinfo is None:
            last = last.replace(tzinfo=timezone.utc)
        days_since = (now - last).days
        decayed = self.status_score - days_since * self.typical_decay_per_day
        return max(0.0, min(100.0, decayed))


@dataclass(frozen=True)
class TaskSpec:
    id: str
    title: str
    zone_key: str
    minutes: int
    energy: str
    impact_score: float
    cooldown_hours: int
    category: str = "fresh"
    tags: list[str] = field(default_factory=list)


@dataclass(frozen=True)
class CompletionRecord:
    task_id: str
    completed_at: datetime


@dataclass(frozen=True)
class MatchPreferences:
    selected_windows: list[str]
    energy_by_window: dict[str, str]
    preferred_minutes_min: int
    preferred_minutes_max: int
    priority_zones: list[str]
    mode: str = "fresh"


@dataclass(frozen=True)
class Recommendation:
    task: TaskSpec | None
    reason: str
    window: str
    energy: str
    score: float | None = None


def normalise_mode(value: str) -> str:
    """Collapse the two spellings of the deep-clean mode.

    The Dart client maps the preference "hotel" to "hotel5" but the task
    catalogue stores "hotel", so the comparison never matched and hotel mode
    returned no task at all. Normalising both sides fixes that for every
    caller instead of patching the comparison in one place.
    """
    return "hotel" if value in ("hotel", "hotel5") else value


def _last_completion(task_id: str, completions: list[CompletionRecord]) -> datetime | None:
    stamps = [c.completed_at for c in completions if c.task_id == task_id]
    return max(stamps) if stamps else None


def score_task(
    task: TaskSpec,
    zone: ZoneState,
    preferences: MatchPreferences,
    now: datetime,
) -> float:
    """Higher is more worth doing right now."""
    score = 0.0
    if zone.zone_key in preferences.priority_zones:
        score += 30.0
    # The less fresh a zone is, the more urgent its tasks become.
    score += (100.0 - zone.current_freshness(now)) * 0.5
    score += task.impact_score * 0.3
    score += (4 - zone.priority) * 10.0
    return score


def find_best_task(
    tasks: list[TaskSpec],
    zones: list[ZoneState],
    preferences: MatchPreferences,
    completions: list[CompletionRecord],
    now: datetime | None = None,
    window: str | None = None,
) -> Recommendation:
    now = now or datetime.now(timezone.utc)
    window = window or current_window(now)
    energy = preferences.energy_by_window.get(window, "medium")

    mode = normalise_mode(preferences.mode)
    in_mode = [t for t in tasks if normalise_mode(t.category) == mode]
    zones_by_key = {z.zone_key: z for z in zones}

    if window not in preferences.selected_windows:
        return Recommendation(None, "outside_selected_windows", window, energy)

    def within_time(t: TaskSpec) -> bool:
        return (
            preferences.preferred_minutes_min
            <= t.minutes
            <= preferences.preferred_minutes_max
        )

    def is_resting(t: TaskSpec) -> bool:
        """True while a task is still cooling down after being completed."""
        last = _last_completion(t.id, completions)
        if last is None:
            return False
        if last.tzinfo is None:
            last = last.replace(tzinfo=timezone.utc)
        delta = now - last
        # Done today? Never offer it again today.
        if delta.days == 0:
            return True
        return delta.total_seconds() / 3600 < t.cooldown_hours

    # Cooldown is absolute: it applies to the fallback too. Without that, a
    # user whose energy matches nothing was handed back the very task they had
    # just finished.
    eligible = [
        t
        for t in in_mode
        if t.zone_key in zones_by_key and within_time(t) and not is_resting(t)
    ]
    available = [t for t in eligible if t.energy == energy]

    def rank(candidates: list[TaskSpec]) -> list[tuple[TaskSpec, float]]:
        return sorted(
            (
                (task, score_task(task, zones_by_key[task.zone_key], preferences, now))
                for task in candidates
            ),
            key=lambda pair: pair[1],
            reverse=True,
        )

    if not available:
        # Nothing matches today's energy — offer the most worthwhile task that
        # at least fits the time the user has, rather than an empty screen.
        if not eligible:
            return Recommendation(None, "nothing_available", window, energy)
        best, best_score = rank(eligible)[0]
        return Recommendation(
            best, "fallback_any_energy", window, energy, round(best_score, 2)
        )

    best, best_score = rank(available)[0]
    return Recommendation(best, "best_match", window, energy, round(best_score, 2))


def alternatives(
    tasks: list[TaskSpec],
    preferences: MatchPreferences,
    exclude_task_id: str,
    limit: int = 3,
) -> list[TaskSpec]:
    mode = normalise_mode(preferences.mode)
    return [
        t
        for t in tasks
        if normalise_mode(t.category) == mode
        and t.id != exclude_task_id
        and preferences.preferred_minutes_min
        <= t.minutes
        <= preferences.preferred_minutes_max
    ][:limit]
