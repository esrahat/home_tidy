"""SQLAlchemy ORM models.

Column names are snake_case (Postgres convention); the API serialises them as
camelCase so the existing Flutter client can consume the JSON unchanged.

Importing this package registers every mapper, which is what
`app.db.session.create_all` relies on — so keep the re-exports below complete.
"""
from app.models.common import JsonCol, new_uuid, utcnow
from app.models.completion import TaskCompletion
from app.models.preferences import Preferences
from app.models.task import Task
from app.models.user import User
from app.models.webhook import WebhookDelivery
from app.models.zone import Zone

__all__ = [
    "JsonCol",
    "Preferences",
    "Task",
    "TaskCompletion",
    "User",
    "WebhookDelivery",
    "Zone",
    "new_uuid",
    "utcnow",
]
