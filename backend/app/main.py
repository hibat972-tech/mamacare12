from fastapi import Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

try:  # optional: load backend/.env in development
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:  # pragma: no cover
    pass

from app.services import analysis, rules, safety
from app.supabase_auth import fetch_checkins, verified_context

app = FastAPI(title="Rafiqa API", version="0.2.0")

# Development: Flutter web (Chrome) runs on a random localhost port, so any local port is allowed.
# Deployed origins must be added explicitly before release.
app.add_middleware(
    CORSMiddleware,
    allow_origin_regex=r"^http://(localhost|127\.0\.0\.1)(:\d+)?$",
    allow_credentials=False,
    allow_methods=["GET", "POST", "OPTIONS"],
    allow_headers=["Authorization", "Content-Type"],
)


class Checkin(BaseModel):
    mood: int = Field(ge=1, le=5)
    energy: int = Field(ge=1, le=5)
    sleep_hours: float = Field(ge=0, le=24)
    stress: int | None = Field(default=None, ge=1, le=5)
    loneliness: int | None = Field(default=None, ge=1, le=5)


class PreviewRequest(BaseModel):
    checkins: list[Checkin]  # oldest -> newest


class EpdsRequest(BaseModel):
    answers: list[int]


@app.get("/health")
def health():
    return {"status": "ok"}


@app.post("/recommendations/preview")
def preview(req: PreviewRequest):
    """Stateless demo endpoint: check-ins are sent in the request, nothing is read from the database."""
    summary = analysis.summarize([c.model_dump() for c in req.checkins])
    recs = rules.recommend(summary, rules.load_catalog())
    return {"summary": summary, "recommendations": recs}


@app.post("/screening/epds")
def epds(req: EpdsRequest):
    return safety.epds_safety_check(req.answers)


def _mean(rows: list[dict], field: str):
    values = [r[field] for r in rows if r.get(field) is not None]
    return round(sum(values) / len(values), 2) if values else None


@app.get("/demo/summary")
async def demo_summary(context=Depends(verified_context)):
    rows = await fetch_checkins(context, limit=7)
    return {
        "days_recorded": len(rows),
        "mood_mean": _mean(rows, "mood"),
        "energy_mean": _mean(rows, "energy"),
        "sleep_mean": _mean(rows, "sleep_hours"),
        "mode": "synthetic-demo",
    }


@app.get("/recommendations/today")
async def recommendations_today(context=Depends(verified_context)):
    """Recommendations from the signed-in mother's own stored check-ins (requires a Supabase token)."""
    rows = await fetch_checkins(context, limit=7)
    if not rows:
        return {"summary": {}, "recommendations": []}
    summary = analysis.summarize(list(reversed(rows)))  # database returns newest first; analysis wants oldest first
    recs = rules.recommend(summary, rules.load_catalog())
    return {"summary": summary, "recommendations": recs, "mode": "synthetic-demo"}
