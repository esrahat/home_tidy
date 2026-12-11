"""The shared Pydantic base.

Everything is serialised in camelCase so the existing Flutter models
(`Zone.fromJson`, `Task.fromJson`, …) parse API responses without changes.
"""
from __future__ import annotations

from pydantic import BaseModel, ConfigDict


def to_camel(s: str) -> str:
    head, *rest = s.split("_")
    return head + "".join(w.capitalize() for w in rest)


class CamelModel(BaseModel):
    model_config = ConfigDict(
        alias_generator=to_camel,
        populate_by_name=True,
        from_attributes=True,
    )
