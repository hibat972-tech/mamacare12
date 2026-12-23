from datetime import datetime, timedelta, timezone

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

try:  # optional: load backend/.env in development
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:  # pragma: no cover
    pass

from app.services import analysis, context_features, hybrid, rules, safety
from app.supabase_auth import (
    create_history,
    fetch_checkins,
    fetch_feedback,
    fetch_history,
    fetch_profile,
    history_belongs_to_user,
    save_feedback,
    verified_context,
)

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


class FeedbackIn(BaseModel):
    history_id: int
    helpful: int | None = Field(default=None, ge=1, le=5)
    tried: bool | None = None
    suitable: bool | None = None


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
    """Recommendations from the signed-in mother's own stored check-ins (requires a Supabase token).

    Each recommendation is recorded once per day in recommendation_history so that feedback can be linked to it
    and recently shown items can be ranked lower. If the history table is not available, the recommendations are
    still returned, without a history_id.
    """
    if hybrid.enabled() and not hybrid.research_only_enabled():
        raise HTTPException(503, "Hybrid mode requires FICTIONAL_DATA_ONLY=true")
    rows = await fetch_checkins(context, limit=7)
    if not rows:
        return {"summary": {}, "recommendations": []}
    summary = analysis.summarize(list(reversed(rows)))  # database returns newest first; analysis wants oldest first

    day_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    shown_today = {h["recommendation_id"]: h["history_id"] for h in await fetch_history(context, day_start.isoformat())}
    earlier = await fetch_history(context, (day_start - timedelta(days=3)).isoformat(), day_start.isoformat())
    recently_shown = {h["recommendation_id"] for h in earlier}

    catalog = rules.load_catalog()
    if hybrid.enabled():
        profile = await fetch_profile(context)
        if profile.get("consent_version") != "dev-0":
            raise HTTPException(403, "A fictional demo profile with dev-0 consent is required")
        past_feedback = await fetch_feedback(context, [h["history_id"] for h in earlier])
        prior_ratings = context_features.prior_feedback_by_item(earlier, past_feedback)
        ctx = context_features.context(profile, list(reversed(rows)), day_start.date(),
                                       prior_ratings, recently_shown)
        recs = hybrid.rank(ctx, catalog)
    else:
        recs = rules.recommend(summary, catalog, recently_shown)

    new_items = [
        {
            "recommendation_id": r["recommendation_id"],
            "rank": position,
            "reason_text": r["reason"],
            "engine_version": r["engine_version"],
        }
        for position, r in enumerate(recs, start=1)
        if r["recommendation_id"] not in shown_today
    ]
    for stored in await create_history(context, new_items):
        shown_today[stored["recommendation_id"]] = stored["history_id"]

    existing_feedback = await fetch_feedback(context, [shown_today[r["recommendation_id"]] for r in recs if r["recommendation_id"] in shown_today])
    for r in recs:
        history_id = shown_today.get(r["recommendation_id"])
        r["history_id"] = history_id
        fb = existing_feedback.get(history_id)
        r["feedback"] = {"helpful": fb.get("helpful"), "tried": fb.get("tried")} if fb else None
    return {"summary": summary, "recommendations": recs, "mode": "synthetic-demo"}


@app.post("/feedback")
async def feedback(req: FeedbackIn, context=Depends(verified_context)):
    """Store the signed-in mother's feedback about one recommendation she was shown."""
    fields = {k: v for k, v in req.model_dump().items() if k != "history_id" and v is not None}
    if not fields:
        raise HTTPException(422, "Provide at least one feedback field")
    if not await history_belongs_to_user(context, req.history_id):
        raise HTTPException(404, "Recommendation not found")
    await save_feedback(context, req.history_id, fields)
    return {"status": "saved"}
