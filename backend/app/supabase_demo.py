"""Development-only API bridge. No medical decisions or real participant data."""
from fastapi.middleware.cors import CORSMiddleware
import os
import httpx
from fastapi import FastAPI, HTTPException, Depends
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from dotenv import load_dotenv
load_dotenv()
app = FastAPI(title="Rafiqa Supabase integration demo")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000"],
    allow_credentials=False,
    allow_methods=["GET"],
    allow_headers=["Authorization", "Content-Type"],
)
bearer = HTTPBearer(auto_error=False)

async def verified_context(credentials: HTTPAuthorizationCredentials = Depends(bearer)):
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

@app.get("/health")
def health():
    return {"status": "ok", "mode": "synthetic-demo"}

@app.get("/demo/summary")
async def summary(context=Depends(verified_context)):
    url, headers, uid = context
    try:
        async with httpx.AsyncClient(timeout=10) as client:
            response = await client.get(f"{url}/rest/v1/daily_checkins", headers=headers, params={"mother_id": f"eq.{uid}", "select": "mood,energy,sleep_hours", "order": "checkin_date.desc", "limit": 7})
    except httpx.RequestError:
        raise HTTPException(503, "Database unavailable")
    if response.status_code != 200:
        raise HTTPException(503, "Database unavailable")
    rows = response.json()
    def mean(field):
        values = [r[field] for r in rows if r[field] is not None]
        return round(sum(values)/len(values), 2) if values else None
    return {"days_recorded": len(rows), "mood_mean": mean("mood"), "energy_mean": mean("energy"), "sleep_mean": mean("sleep_hours"), "mode": "synthetic-demo"}
