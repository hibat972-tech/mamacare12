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
        "select": "checkin_date,mood,energy,sleep_hours,stress,loneliness,pain,available_minutes,support_now,preferred_type,focus_topic",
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


async def fetch_profile(context) -> dict:
    """Fetch only the profile of the authenticated user, with the user's token."""
    url, headers, uid = context
    params = {"mother_id": f"eq.{uid}",
              "select": "delivery_date,delivery_type,first_child,feeding_type,support_level,support_topics,consent_version,demo_research_opt_in",
              "limit": 1}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/mother_profiles", headers=headers, params=params)
    except httpx.RequestError:
        raise HTTPException(503, "Profile unavailable")
    if response.status_code != 200:
        raise HTTPException(503, "Profile unavailable")
    rows = response.json()
    return rows[0] if rows else {}


# ---- recommendation history and feedback (tables from supabase/migrations/004_recommendation_feedback.sql) ----
# These functions never raise when the tables are missing: the app then simply works without feedback.


async def fetch_history(context, since_iso: str, before_iso: str | None = None) -> list[dict]:
    """Recommendations already shown to the mother in a time window (newest first)."""
    url, headers, uid = context
    params = [
        ("mother_id", f"eq.{uid}"),
        ("select", "history_id,recommendation_id,shown_at,exposure_day,content_version"),
        ("shown_at", f"gte.{since_iso}"),
        ("order", "shown_at.desc"),
    ]
    if before_iso:
        params.append(("shown_at", f"lt.{before_iso}"))
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/recommendation_history", headers=headers, params=params)
    except httpx.RequestError:
        return []
    return response.json() if response.status_code == 200 else []


async def create_history(context, items: list[dict]) -> list[dict]:
    """Record that these recommendations were shown. Returns the stored rows (with history_id)."""
    url, headers, uid = context
    if not items:
        return []
    body = [{**item, "mother_id": uid} for item in items]
    versioned = all(item.get("exposure_day") is not None for item in items)
    post_headers = {**headers, "Prefer": "return=representation" + (",resolution=ignore-duplicates" if versioned else "")}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.post(f"{url}/rest/v1/recommendation_history", headers=post_headers, json=body,
                                         params={"on_conflict": "mother_id,exposure_day,recommendation_id,content_version"} if versioned else None)
    except httpx.RequestError:
        return []
    return response.json() if response.status_code in (200, 201) else []


async def fetch_feedback(context, history_ids: list[int]) -> dict[int, dict]:
    """Existing feedback of the mother for these history rows, keyed by history_id."""
    url, headers, uid = context
    if not history_ids:
        return {}
    ids = ",".join(str(i) for i in history_ids)
    params = {"mother_id": f"eq.{uid}", "select": "history_id,helpful,tried,suitable,rated_at", "history_id": f"in.({ids})"}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/recommendation_feedback", headers=headers, params=params)
    except httpx.RequestError:
        return {}
    if response.status_code != 200:
        return {}
    return {row["history_id"]: row for row in response.json()}


async def history_belongs_to_user(context, history_id: int) -> bool:
    url, headers, uid = context
    params = {"mother_id": f"eq.{uid}", "history_id": f"eq.{history_id}", "select": "history_id"}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/recommendation_history", headers=headers, params=params)
    except httpx.RequestError:
        raise HTTPException(503, "Database unavailable")
    if response.status_code != 200:
        raise HTTPException(503, "Database unavailable")
    return len(response.json()) > 0


async def save_feedback(context, history_id: int, fields: dict) -> None:
    """Insert or update the mother's feedback for one shown recommendation (only the given fields change)."""
    url, headers, uid = context
    body = {"history_id": history_id, "mother_id": uid, **fields}
    post_headers = {**headers, "Prefer": "resolution=merge-duplicates"}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.post(f"{url}/rest/v1/recommendation_feedback", headers=post_headers, json=body)
    except httpx.RequestError:
        raise HTTPException(503, "Database unavailable")
    if response.status_code not in (200, 201, 204):
        raise HTTPException(503, "Database unavailable")


# ---- EPDS screening results (table from supabase/migrations/009_epds_screenings.sql) ----


async def save_screening(context, result: dict) -> bool:
    """Store the result of a screening (total and flags only). Returns False if it could not be stored."""
    url, headers, uid = context
    body = {"mother_id": uid, "total_score": result["total_score"],
            "item10_flag": result["item10_flag"], "safety_mode": result["safety_mode"]}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.post(f"{url}/rest/v1/epds_screenings", headers=headers, json=body)
    except httpx.RequestError:
        return False
    return response.status_code in (200, 201)


async def fetch_latest_screening(context) -> dict | None:
    """Most recent screening of the signed-in mother, or None (also when the table is missing)."""
    url, headers, uid = context
    params = {"mother_id": f"eq.{uid}", "select": "screened_at,total_score,item10_flag,safety_mode",
              "order": "screened_at.desc", "limit": 1}
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/epds_screenings", headers=headers, params=params)
    except httpx.RequestError:
        return None
    if response.status_code != 200:
        return None
    rows = response.json()
    return rows[0] if isinstance(rows, list) and rows and isinstance(rows[0], dict) else None
