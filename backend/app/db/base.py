"""The declarative base every ORM model inherits from.

Kept in its own module so `app.models.*` can import it without pulling in the
engine, which would make the mappers depend on a reachable database URL.
"""
from sqlalchemy.orm import DeclarativeBase


class Base(DeclarativeBase):
    pass
