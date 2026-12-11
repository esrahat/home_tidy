"""Pydantic request/response schemas, grouped by the resource they describe."""
from app.schemas.auth import LoginIn, RegisterIn, TokenOut, UserOut
from app.schemas.base import CamelModel, to_camel
from app.schemas.catalogue import PreferencesIO, TaskOut, ZoneOut, ZoneUpdate
from app.schemas.completion import CompletionIn, CompletionOut
from app.schemas.meta import HealthOut
from app.schemas.recommendation import RecommendationOut

__all__ = [
    "CamelModel",
    "CompletionIn",
    "CompletionOut",
    "HealthOut",
    "LoginIn",
    "PreferencesIO",
    "RecommendationOut",
    "RegisterIn",
    "TaskOut",
    "TokenOut",
    "UserOut",
    "ZoneOut",
    "ZoneUpdate",
    "to_camel",
]
