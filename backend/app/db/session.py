"""Async SQLAlchemy engine and session handling."""
from collections.abc import AsyncGenerator

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker, create_async_engine

from app.core.config import get_settings
from app.db.base import Base

_settings = get_settings()

engine = create_async_engine(
    _settings.database_url,
    echo=False,
    pool_pre_ping=True,
)

SessionLocal = async_sessionmaker(engine, expire_on_commit=False, class_=AsyncSession)


async def get_session() -> AsyncGenerator[AsyncSession, None]:
    async with SessionLocal() as session:
        yield session


async def create_all() -> None:
    """Create tables that do not exist yet. Alembic takes over from here once
    the schema needs versioned migrations."""
    import app.models  # noqa: F401  (import registers the mappers)

    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
