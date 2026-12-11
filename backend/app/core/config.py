"""Runtime configuration, read from the environment.

Nothing secret is ever hard-coded: the database URL, the JWT signing key and
the outgoing webhook URL all come from environment variables, which is what
lets the same image run locally and on Cloud Run.
"""
from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Tidy Home API"
    environment: str = "development"

    # postgresql+asyncpg://user:password@host:5432/dbname
    database_url: str = "postgresql+asyncpg://localhost:5432/tidy_home"

    jwt_secret: str = "change-me-in-production"
    jwt_algorithm: str = "HS256"
    jwt_expire_minutes: int = 60 * 24 * 14

    # Where a completed task is announced. Empty disables the webhook.
    completion_webhook_url: str = ""
    # Proves to the Apps Script endpoint that the event came from this backend.
    webhook_shared_secret: str = ""
    webhook_timeout_seconds: float = 5.0

    cors_origins: str = "*"

    @property
    def cors_origin_list(self) -> list[str]:
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()
