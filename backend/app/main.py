from datetime import date, datetime, timedelta, timezone
from typing import Literal
import json

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

try:  # optional: load backend/.env in development
    from dotenv import load_dotenv

    load_dotenv()
except ImportError:  # pragma: no cover
    pass

from app.services import analysis, context_features, hybrid, localization, rules, safety
from app.supabase_auth import (
    create_history,
    fetch_checkins,
    fetch_latest_screening,
    fetch_feedback,
    fetch_history,
    fetch_profile,
    history_belongs_to_user,
    save_feedback,
    save_screening,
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
def preview(req: PreviewRequest, lang: Literal["ar", "en"] = "ar"):
    """Stateless demo endpoint: check-ins are sent in the request, nothing is read from the database."""
    summary = analysis.summarize([c.model_dump() for c in req.checkins])
    recs = rules.recommend(summary, rules.load_catalog())
    return {"summary": summary, "recommendations": [localization.card(r, lang) for r in recs]}


@app.post("/screening/epds")
def epds(req: EpdsRequest):
    try:
        return safety.epds_safety_check(req.answers)
    except ValueError as e:
        raise HTTPException(422, str(e)) from e


@app.post("/screening/epds/submit")
async def epds_submit(req: EpdsRequest, lang: Literal["ar", "en"] = "ar", context=Depends(verified_context)):
    """Score the screening, store the result for the signed-in mother and return it.

    The result is returned even when it cannot be stored, so that the safety screen is never skipped.
    """
    try:
        result = safety.epds_safety_check(req.answers)
    except ValueError as e:
        raise HTTPException(422, str(e)) from e
    saved = await save_screening(context, result)
    return {**result, "saved": saved, "safety": safety.safety_message(lang) if result["safety_mode"] else None}


@app.get("/screening/latest")
async def screening_latest(lang: Literal["ar", "en"] = "ar", context=Depends(verified_context)):
    latest = await fetch_latest_screening(context)
    safety_mode = bool(latest and latest.get("safety_mode"))
    return {"latest": latest, "safety_mode": safety_mode,
            "safety": safety.safety_message(lang) if safety_mode else None}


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
async def recommendations_today(lang: Literal["ar", "en"] = "ar", local_day: date | None = None, context=Depends(verified_context)):
    """Recommendations from the signed-in mother's own stored check-ins (requires a Supabase token).

    Each recommendation is recorded once per day in recommendation_history so that feedback can be linked to it
    and recently shown items can be ranked lower. If the history table is not available, the recommendations are
    still returned, without a history_id.
    """
    if hybrid.enabled() and not hybrid.research_only_enabled():
        raise HTTPException(503, "Hybrid mode requires FICTIONAL_DATA_ONLY=true")
    # Safety comes first: after a screening that triggered safety mode, ordinary suggestions are not shown.
    latest_screening = await fetch_latest_screening(context)
    if latest_screening and latest_screening.get("safety_mode") is True:
        return {"summary": {}, "recommendations": [], "safety_mode": True, "safety": safety.safety_message(lang)}
    rows = await fetch_checkins(context, limit=7)
    if not rows:
        return {"summary": {}, "recommendations": []}
    summary = analysis.summarize(list(reversed(rows)))  # database returns newest first; analysis wants oldest first

    day_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    selected_day = local_day if local_day and abs((local_day - day_start.date()).days) <= 1 else day_start.date()
    today_rows = await fetch_history(context, (day_start - timedelta(days=1)).isoformat() if hybrid.enabled() else day_start.isoformat())
    shown_today = {h["recommendation_id"]: h["history_id"] for h in today_rows}
    earlier = await fetch_history(context, (day_start - timedelta(days=5 if hybrid.enabled() else 3)).isoformat(),
                                  None if hybrid.enabled() else day_start.isoformat())
    recently_shown = {h["recommendation_id"] for h in earlier}

    catalog = rules.load_catalog()
    if hybrid.enabled():
        profile = await fetch_profile(context)
        if profile.get("consent_version") != "dev-0":
            raise HTTPException(403, "A fictional demo profile with dev-0 consent is required")
        # Never associate legacy ratings with revised content.
        versions = {r["recommendation_id"]: r["content_version"] for r in catalog}
        earlier = [h for h in earlier if h.get("content_version") == versions.get(h["recommendation_id"]) and
                   h.get("exposure_day") and
                   (selected_day - timedelta(days=3)).isoformat() <= h["exposure_day"] < selected_day.isoformat()]
        recently_shown = {h["recommendation_id"] for h in earlier}
        shown_today = {h["recommendation_id"]: h["history_id"] for h in today_rows
                       if h.get("content_version") == versions.get(h["recommendation_id"]) and
                       h.get("exposure_day") == selected_day.isoformat()}
        past_feedback = await fetch_feedback(context, [h["history_id"] for h in earlier])
        prior_ratings = context_features.prior_feedback_by_item(earlier, past_feedback)
        ctx = context_features.context(profile, list(reversed(rows)), selected_day,
                                       prior_ratings, recently_shown)
        recs = hybrid.rank(ctx, catalog)
    else:
        recs = rules.recommend(summary, catalog, recently_shown)

    new_items = []
    eligible = {item["recommendation_id"]: (item, baseline)
                for item, _, baseline in context_features.candidates(ctx, catalog)} if hybrid.enabled() else {}
    for position, r in enumerate(recs, start=1):
        iid = r["recommendation_id"]
        if iid in shown_today:
            continue
        record = {"recommendation_id": iid, "rank": position, "reason_text": r["reason"],
                  "engine_version": r["engine_version"]}
        if hybrid.enabled():
            item, baseline = eligible[iid]
            opt_in = profile.get("demo_research_opt_in") is True
            record.update(exposure_day=selected_day.isoformat(), content_version=r["content_version"],
                          model_version=r.get("model_version"), feature_version=context_features.FEATURE_VERSION,
                          displayed_language=lang, catalogue_hash=hybrid.catalog_digest(catalog),
                          ranking_score=r["score"], baseline_score=baseline, demo_research_at_show=opt_in,
                          feature_snapshot=context_features.item_features(ctx, item) if opt_in else None)
        new_items.append(record)
    for stored in await create_history(context, new_items):
        shown_today[stored["recommendation_id"]] = stored["history_id"]
    # Concurrent requests can encounter an existing unique exposure. Recover its ID.
    if hybrid.enabled() and any(i["recommendation_id"] not in shown_today for i in new_items):
        for h in await fetch_history(context, (day_start - timedelta(days=1)).isoformat()):
            if h.get("exposure_day") == selected_day.isoformat() and h.get("content_version") == versions.get(h["recommendation_id"]):
                shown_today[h["recommendation_id"]] = h["history_id"]

    existing_feedback = await fetch_feedback(context, [shown_today[r["recommendation_id"]] for r in recs if r["recommendation_id"] in shown_today])
    for r in recs:
        history_id = shown_today.get(r["recommendation_id"])
        r["history_id"] = history_id
        fb = existing_feedback.get(history_id)
        r["feedback"] = {"helpful": fb.get("helpful"), "tried": fb.get("tried")} if fb else None
        if hybrid.enabled() and fb and r["feedback"] is not None:
            r["feedback"]["suitable"] = fb.get("suitable")
    return {"summary": summary, "recommendations": [localization.card(r, lang) for r in recs], "mode": "synthetic-demo"}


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

@app.get("/library")
async def knowledge_library(lang: Literal["ar", "en"] = "ar", context=Depends(verified_context)):
    if not hybrid.research_only_enabled():
        raise HTTPException(503, "Development mode only")
    profile = await fetch_profile(context)
    if profile.get("consent_version") != "dev-0":
        raise HTTPException(403, "Development profile required")
    items = [{**rules.presentation_fields(item), "tags": item["tags"].split("|")}
             for item in rules.load_catalog() if item.get("eligibility") == "demo_candidate"
             and item.get("recommendation_type") == "informational"]
    extra_path = rules.CATALOG_PATH.with_name("library_extras.json")
    if extra_path.is_file():
        # Separate original nonclinical reading material; not eligible for ML ranking.
        for article in json.loads(extra_path.read_text(encoding="utf8")):
            items.append({**rules.presentation_fields(article), "tags": article["tags"]})
    return {"items": [localization.card(item, lang) for item in items]}
