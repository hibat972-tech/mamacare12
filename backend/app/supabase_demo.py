"""Kept so the old command `uvicorn app.supabase_demo:app` still works. The demo routes now live in app.main."""
from app.main import app  # noqa: F401
