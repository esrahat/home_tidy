"""The single router the application mounts.

Adding an endpoint group means adding a module under `routes/` and one line
here — `main.py` never changes.
"""
from fastapi import APIRouter

from app.api.routes import auth, catalogue, completions, meta, recommendations

api_router = APIRouter()
api_router.include_router(meta.router)
api_router.include_router(auth.router)
api_router.include_router(catalogue.router)
api_router.include_router(completions.router)
api_router.include_router(recommendations.router)
