"""Password hashing and JWT issuing/verification.

Deliberately free of FastAPI imports: this is pure crypto, unit-testable on
its own. The request-time dependency that turns a bearer token into a `User`
lives in `app.api.deps`.
"""
from __future__ import annotations

from datetime import datetime, timedelta, timezone

import bcrypt
import jwt

from app.core.config import get_settings


class InvalidToken(Exception):
    """Raised when a token is missing, malformed, expired or badly signed."""


def hash_password(password: str) -> str:
    return bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode()


def verify_password(password: str, password_hash: str) -> bool:
    try:
        return bcrypt.checkpw(password.encode(), password_hash.encode())
    except ValueError:
        return False


def create_access_token(user_id: str) -> tuple[str, int]:
    """Returns the signed token and how many seconds it is good for."""
    settings = get_settings()
    expires_in = settings.jwt_expire_minutes * 60
    payload = {
        "sub": user_id,
        "iat": datetime.now(timezone.utc),
        "exp": datetime.now(timezone.utc) + timedelta(seconds=expires_in),
    }
    token = jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)
    return token, expires_in


def read_access_token(token: str) -> str:
    """Verifies a token and returns the user id it carries.

    The id always comes from the signed payload, never from a header or body
    the client controls.
    """
    settings = get_settings()
    try:
        payload = jwt.decode(
            token, settings.jwt_secret, algorithms=[settings.jwt_algorithm]
        )
    except jwt.PyJWTError as exc:
        raise InvalidToken("Invalid token") from exc

    user_id = payload.get("sub")
    if not user_id:
        raise InvalidToken("Invalid token")
    return user_id
