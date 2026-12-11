"""Mounts the GraphQL schema behind the same bearer token as REST."""
from __future__ import annotations

from fastapi import Depends
from strawberry.fastapi import GraphQLRouter

from app.api.deps import get_current_user
from app.graphql.schema import schema


def build_router() -> GraphQLRouter:
    async def context_getter(user=Depends(get_current_user)):
        return {"user": user}

    return GraphQLRouter(schema, context_getter=context_getter)
