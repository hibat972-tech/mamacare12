"""Supabase token verification and data access for FastAPI.

The user's own access token is forwarded to Supabase, so Row Level Security
applies to every query made on the mother's behalf. No secret key is used here.
"""
import os

import httpx
from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

bearer = HTTPBearer(auto_error=False)


async def verified_context(credentials: HTTPAuthorizationCredentials = Depends(bearer)):
    """Return (supabase_url, request_headers, user_id) for a valid session token."""
    if credentials is None:
        raise HTTPException(401, "Authentication required")
    url = os.getenv("SUPABASE_URL", "").rstrip("/")
    key = os.getenv("SUPABASE_PUBLISHABLE_KEY", "")
    if not url.startswith("https://") or not key:
        raise HTTPException(503, "Supabase configuration missing")
    headers = {"apikey": key, "Authorization": f"Bearer {credentials.credentials}"}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/auth/v1/user", headers=headers)
    except httpx.RequestError:
        raise HTTPException(503, "Authentication service unavailable")
    if response.status_code in (401, 403):
        raise HTTPException(401, "Invalid session")
    if response.status_code != 200 or not response.json().get("id"):
        raise HTTPException(503, "Authentication service unavailable")
    return url, headers, response.json()["id"]


async def fetch_checkins(context, limit: int = 7) -> list[dict]:
    """Latest check-ins of the signed-in mother, newest first."""
    url, headers, uid = context
    params = {
        "mother_id": f"eq.{uid}",
        "select": "checkin_date,mood,energy,sleep_hours,stress,loneliness",
        "order": "checkin_date.desc",
        "limit": limit,
    }
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/daily_checkins", headers=headers, params=params)
    except httpx.RequestError:
        raise HTTPException(503, "Database unavailable")
    if response.status_code != 200:
        raise HTTPException(503, "Database unavailable")
    return response.json()
