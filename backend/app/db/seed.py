"""The starting catalogue: the zones and tasks every new account begins with.

Mirrors lib/services/seed_data.dart so the API and the offline Flutter app
agree on ids.
"""
from __future__ import annotations

import logging

from sqlalchemy import select

log = logging.getLogger(__name__)

ZONES = [
    {"zone_key": "kitchen", "name": "Kitchen", "priority": 1, "status_score": 50.0, "typical_decay_per_day": 5.0},
    {"zone_key": "living_room", "name": "Living Room", "priority": 1, "status_score": 60.0, "typical_decay_per_day": 4.0},
    {"zone_key": "bathroom", "name": "Bathroom", "priority": 2, "status_score": 70.0, "typical_decay_per_day": 6.0},
    {"zone_key": "bedroom", "name": "Bedroom", "priority": 2, "status_score": 65.0, "typical_decay_per_day": 3.0},
    {"zone_key": "entryway", "name": "Entryway", "priority": 3, "status_score": 55.0, "typical_decay_per_day": 7.0},
    {"zone_key": "dining_room", "name": "Dining Room", "priority": 3, "status_score": 60.0, "typical_decay_per_day": 4.0},
]

TASKS = [
    {
        "id": "kitchen_1", "title": "Quick Counter Wipe", "zone_key": "kitchen",
        "minutes": 2, "energy": "low", "type": "surface",
        "steps": ["Clear items from counter", "Wipe with damp cloth", "Put items back neatly"],
        "tags": ["quick", "surface", "daily"], "impact_score": 15.0,
        "cooldown_hours": 12, "category": "fresh",
    },
    {
        "id": "kitchen_2", "title": "Load Dishwasher", "zone_key": "kitchen",
        "minutes": 3, "energy": "low", "type": "dishes",
        "steps": ["Collect dirty dishes", "Rinse if needed", "Load dishwasher", "Start cycle"],
        "tags": ["dishes", "quick"], "impact_score": 20.0,
        "cooldown_hours": 6, "category": "fresh",
    },
    {
        "id": "kitchen_3", "title": "Deep Clean Sink", "zone_key": "kitchen",
        "minutes": 5, "energy": "medium", "type": "deep",
        "steps": ["Remove items from sink", "Scrub with cleaner", "Rinse thoroughly", "Dry with clean cloth"],
        "tags": ["deep", "sink"], "impact_score": 30.0,
        "cooldown_hours": 48, "category": "hotel",
    },
    {
        "id": "living_1", "title": "Tidy Cushions & Blankets", "zone_key": "living_room",
        "minutes": 2, "energy": "low", "type": "tidy",
        "steps": ["Fluff and arrange cushions", "Fold blankets neatly", "Straighten throw pillows"],
        "tags": ["quick", "tidy"], "impact_score": 12.0,
        "cooldown_hours": 12, "category": "fresh",
    },
    {
        "id": "living_2", "title": "Quick Surface Dust", "zone_key": "living_room",
        "minutes": 5, "energy": "medium", "type": "dust",
        "steps": ["Dust coffee table", "Dust side tables", "Wipe TV stand"],
        "tags": ["dust", "surface"], "impact_score": 18.0,
        "cooldown_hours": 24, "category": "fresh",
    },
    {
        "id": "living_3", "title": "Vacuum High-Traffic Areas", "zone_key": "living_room",
        "minutes": 10, "energy": "high", "type": "vacuum",
        "steps": ["Pick up items from floor", "Vacuum main walkways", "Vacuum under furniture edges"],
        "tags": ["vacuum", "floor"], "impact_score": 35.0,
        "cooldown_hours": 72, "category": "hotel",
    },
    {
        "id": "bathroom_1", "title": "Quick Mirror & Sink Wipe", "zone_key": "bathroom",
        "minutes": 2, "energy": "low", "type": "surface",
        "steps": ["Wipe mirror with glass cleaner", "Wipe sink and faucet", "Dry with clean cloth"],
        "tags": ["quick", "surface"], "impact_score": 15.0,
        "cooldown_hours": 12, "category": "fresh",
    },
    {
        "id": "bathroom_2", "title": "Toilet Quick Clean", "zone_key": "bathroom",
        "minutes": 3, "energy": "low", "type": "toilet",
        "steps": ["Spray cleaner inside bowl", "Wipe exterior with disinfectant", "Flush"],
        "tags": ["toilet", "quick"], "impact_score": 20.0,
        "cooldown_hours": 24, "category": "fresh",
    },
    {
        "id": "bathroom_3", "title": "Shower Quick Scrub", "zone_key": "bathroom",
        "minutes": 5, "energy": "medium", "type": "deep",
        "steps": ["Spray shower walls", "Scrub with brush", "Rinse thoroughly"],
        "tags": ["shower", "deep"], "impact_score": 25.0,
        "cooldown_hours": 48, "category": "hotel",
    },
    {
        "id": "bedroom_1", "title": "Make Bed", "zone_key": "bedroom",
        "minutes": 2, "energy": "low", "type": "tidy",
        "steps": ["Straighten sheets", "Fluff pillows", "Smooth comforter"],
        "tags": ["quick", "bed"], "impact_score": 18.0,
        "cooldown_hours": 12, "category": "fresh",
    },
    {
        "id": "bedroom_2", "title": "Tidy Nightstand", "zone_key": "bedroom",
        "minutes": 3, "energy": "low", "type": "tidy",
        "steps": ["Put items in place", "Wipe surface", "Organize essentials"],
        "tags": ["quick", "tidy"], "impact_score": 12.0,
        "cooldown_hours": 24, "category": "fresh",
    },
    {
        "id": "entryway_1", "title": "Organize Entryway", "zone_key": "entryway",
        "minutes": 3, "energy": "low", "type": "tidy",
        "steps": ["Put shoes in place", "Hang coats properly", "Clear clutter"],
        "tags": ["quick", "organize"], "impact_score": 15.0,
        "cooldown_hours": 12, "category": "fresh",
    },
    {
        "id": "entryway_2", "title": "Wipe Entryway Surfaces", "zone_key": "entryway",
        "minutes": 2, "energy": "low", "type": "surface",
        "steps": ["Wipe console table", "Clean door handles", "Dust if needed"],
        "tags": ["quick", "surface"], "impact_score": 10.0,
        "cooldown_hours": 24, "category": "fresh",
    },
]

DEFAULT_PREFERENCES = {
    "selected_windows": ["morning", "midday", "after_work", "evening", "before_sleep"],
    "energy_by_window": {
        "morning": "medium",
        "midday": "low",
        "after_work": "low",
        "evening": "low",
        "before_sleep": "low",
    },
    "preferred_minutes_min": 2,
    "preferred_minutes_max": 20,
    "priority_zones": ["kitchen", "living_room"],
    "mess_baseline": "medium",
    "mode": "fresh",
}


async def seed_task_catalogue() -> None:
    """Insert catalogue tasks that are not there yet.

    Safe to run on every boot, which is what makes a fresh Cloud Run revision
    usable immediately.
    """
    from app.db.session import SessionLocal
    from app.models import Task

    async with SessionLocal() as session:
        existing = set(await session.scalars(select(Task.id)))
        added = 0
        for row in TASKS:
            if row["id"] in existing:
                continue
            session.add(Task(**row))
            added += 1
        if added:
            await session.commit()
            log.info("seeded %s catalogue tasks", added)
