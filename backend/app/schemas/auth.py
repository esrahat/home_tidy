"""Registration, login and the bearer token."""
from __future__ import annotations

from pydantic import BaseModel, ConfigDict, EmailStr, Field

from app.schemas.base import CamelModel


class RegisterIn(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8)
    display_name: str = Field(default="", alias="displayName")

    model_config = ConfigDict(populate_by_name=True)


class LoginIn(BaseModel):
    email: EmailStr
    password: str


class TokenOut(CamelModel):
    access_token: str
    token_type: str = "bearer"
    expires_in: int


class UserOut(CamelModel):
    id: str
    email: str
    display_name: str
