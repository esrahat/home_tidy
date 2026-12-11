"""Read-only GraphQL layer."""
from app.graphql.router import build_router
from app.graphql.schema import schema

__all__ = ["build_router", "schema"]
