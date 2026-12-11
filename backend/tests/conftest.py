"""Test harness.

The suite runs against SQLite so it needs no database server — the models
use a JSON column that becomes JSONB only on Postgres.
"""
import os
import tempfile

# Must be set before app.core.config is imported: the engine is built at import time.
_tmp = tempfile.NamedTemporaryFile(suffix=".sqlite3", delete=False)
_tmp.close()
os.environ["DATABASE_URL"] = f"sqlite+aiosqlite:///{_tmp.name}"
os.environ["JWT_SECRET"] = "test-secret-not-used-anywhere-real"
os.environ["COMPLETION_WEBHOOK_URL"] = ""

import pytest  # noqa: E402
import pytest_asyncio  # noqa: E402
from httpx import ASGITransport, AsyncClient  # noqa: E402

from app.db.session import create_all  # noqa: E402
from app.db.seed import seed_task_catalogue  # noqa: E402
from app.main import app  # noqa: E402


@pytest_asyncio.fixture
async def client():
    await create_all()
    await seed_task_catalogue()
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


@pytest_asyncio.fixture
async def auth_client(client):
    """A client already registered and carrying a bearer token."""
    import uuid

    email = f"user-{uuid.uuid4().hex[:8]}@example.com"
    res = await client.post(
        "/auth/register",
        json={"email": email, "password": "StrongPass123", "displayName": "Test"},
    )
    assert res.status_code == 201, res.text
    token = res.json()["accessToken"]
    client.headers["Authorization"] = f"Bearer {token}"
    return client
