"""Unit tests for the recommendation rules.

The matcher is a pure function, so these need no database and no server.
"""
from datetime import datetime, timedelta, timezone

from app.services.matcher import (
    CompletionRecord,
    MatchPreferences,
    TaskSpec,
    ZoneState,
    find_best_task,
    normalise_mode,
    score_task,
)
from app.services.time_window import current_window

NOW = datetime(2026, 6, 10, 13, 0, tzinfo=timezone.utc)  # midday


def zone(key="kitchen", priority=1, score=50.0, decay=5.0, last=None):
    return ZoneState(
        zone_key=key, name=key.title(), priority=priority,
        status_score=score, typical_decay_per_day=decay, last_completed_at=last,
    )


def task(tid="t1", key="kitchen", minutes=3, energy="low",
         impact=20.0, cooldown=6, category="fresh"):
    return TaskSpec(
        id=tid, title=tid, zone_key=key, minutes=minutes, energy=energy,
        impact_score=impact, cooldown_hours=cooldown, category=category,
    )


def prefs(**kw):
    base = dict(
        selected_windows=["midday"],
        energy_by_window={"midday": "low"},
        preferred_minutes_min=2,
        preferred_minutes_max=20,
        priority_zones=[],
        mode="fresh",
    )
    base.update(kw)
    return MatchPreferences(**base)


class TestWindows:
    def test_windows_cover_the_whole_day(self):
        hours = {current_window(NOW.replace(hour=h)) for h in range(24)}
        assert hours == {"morning", "midday", "after_work", "evening", "before_sleep"}

    def test_boundaries(self):
        assert current_window(NOW.replace(hour=5)) == "morning"
        assert current_window(NOW.replace(hour=9)) == "midday"
        assert current_window(NOW.replace(hour=17)) == "after_work"
        assert current_window(NOW.replace(hour=23)) == "before_sleep"


class TestFreshness:
    def test_a_zone_never_done_is_not_fresh(self):
        assert zone().current_freshness(NOW) == 0.0

    def test_freshness_decays_by_the_day(self):
        z = zone(score=100.0, decay=10.0, last=NOW - timedelta(days=3))
        assert z.current_freshness(NOW) == 70.0

    def test_freshness_is_clamped_at_both_ends(self):
        stale = zone(score=10.0, decay=50.0, last=NOW - timedelta(days=9))
        assert stale.current_freshness(NOW) == 0.0
        just_done = zone(score=100.0, decay=5.0, last=NOW)
        assert just_done.current_freshness(NOW) == 100.0


class TestSelection:
    def test_picks_a_task_matching_energy_and_time(self):
        result = find_best_task([task()], [zone()], prefs(), [], now=NOW)
        assert result.task is not None
        assert result.task.id == "t1"
        assert result.reason == "best_match"

    def test_a_task_done_today_is_never_offered_again_today(self):
        done = [CompletionRecord("t1", NOW - timedelta(hours=1))]
        result = find_best_task([task()], [zone()], prefs(), done, now=NOW)
        assert result.task is None or result.task.id != "t1"

    def test_cooldown_blocks_a_task_from_an_earlier_day(self):
        done = [CompletionRecord("t1", NOW - timedelta(days=1, hours=1))]
        long_cooldown = task(cooldown=72)
        result = find_best_task([long_cooldown], [zone()], prefs(), done, now=NOW)
        assert result.task is None

    def test_cooldown_expiry_makes_a_task_available_again(self):
        done = [CompletionRecord("t1", NOW - timedelta(days=5))]
        result = find_best_task([task(cooldown=72)], [zone()], prefs(), done, now=NOW)
        assert result.task is not None

    def test_energy_mismatch_falls_back_rather_than_showing_nothing(self):
        high = task(energy="high")
        result = find_best_task([high], [zone()], prefs(), [], now=NOW)
        assert result.task is not None
        assert result.reason == "fallback_any_energy"

    def test_a_task_outside_the_time_budget_is_skipped(self):
        long_task = task(minutes=45, energy="low")
        result = find_best_task([long_task], [zone()], prefs(), [], now=NOW)
        assert result.task is None
        assert result.reason == "nothing_available"

    def test_nothing_is_offered_outside_the_chosen_windows(self):
        result = find_best_task(
            [task()], [zone()], prefs(selected_windows=["morning"]), [], now=NOW
        )
        assert result.task is None
        assert result.reason == "outside_selected_windows"


class TestScoring:
    def test_a_priority_zone_outranks_an_equal_task(self):
        plain = score_task(task(), zone(), prefs(), NOW)
        favoured = score_task(task(), zone(), prefs(priority_zones=["kitchen"]), NOW)
        assert favoured == plain + 30.0

    def test_a_staler_zone_scores_higher(self):
        fresh = score_task(task(), zone(score=100.0, last=NOW), prefs(), NOW)
        stale = score_task(task(), zone(score=0.0, last=None), prefs(), NOW)
        assert stale > fresh

    def test_the_highest_scoring_task_wins(self):
        tasks = [
            task("low_impact", key="bedroom", impact=5.0),
            task("high_impact", key="kitchen", impact=90.0),
        ]
        zones = [zone("kitchen", priority=1), zone("bedroom", priority=3)]
        result = find_best_task(tasks, zones, prefs(), [], now=NOW)
        assert result.task.id == "high_impact"


class TestModes:
    def test_both_spellings_of_hotel_mode_mean_the_same_thing(self):
        assert normalise_mode("hotel") == normalise_mode("hotel5")

    def test_hotel_mode_returns_a_task(self):
        """Regression: the Dart client mapped the preference 'hotel' to
        'hotel5' while the catalogue stored 'hotel', so hotel mode matched
        nothing at all."""
        deep = task("deep", energy="low", category="hotel")
        result = find_best_task([deep], [zone()], prefs(mode="hotel"), [], now=NOW)
        assert result.task is not None
        assert result.task.id == "deep"

    def test_modes_do_not_leak_into_each_other(self):
        deep = task("deep", category="hotel")
        result = find_best_task([deep], [zone()], prefs(mode="fresh"), [], now=NOW)
        assert result.task is None
