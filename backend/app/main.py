"""Tidy Home API — application assembly.

Everything substantive lives in the packages below; this module only wires
them together, so adding a feature rarely means touching it:

    app/api        HTTP routes and the dependencies they share
    app/core       configuration and security primitives
    app/db         engine, session, seed data
    app/models     SQLAlchemy ORM models
    app/schemas    Pydantic request/response shapes
    app/services   business logic, independent of FastAPI
    app/graphql    read-only GraphQL layer
"""
import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.router import api_router
from app.core.config import get_settings
from app.db.seed import seed_task_catalogue
from app.db.session import create_all
from app.graphql.router import build_router as build_graphql_router

logging.basicConfig(level=logging.INFO)

settings = get_settings()


@asynccontextmanager
async def lifespan(_: FastAPI):
    await create_all()
    await seed_task_catalogue()
    yield


def create_app() -> FastAPI:
    application = FastAPI(
        title=settings.app_name,
        version="1.0.0",
        lifespan=lifespan,
        description=(
            "Backend for Tidy Home: zones, the task catalogue, completion "
            "history and the server-side task recommendation."
        ),
    )
    application.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )
    application.include_router(api_router)
    application.include_router(build_graphql_router(), prefix="/graphql")
    return application


app = create_app()
