"""Shared training/serving contract. Synthetic development only, not a clinical gate."""
from datetime import date
from statistics import mean
from math import isfinite

from app.services import analysis, rules

FEATURE_VERSION = "context-v2"
TOPICS = ("sleep", "stress", "loneliness", "physical_recovery", "baby_care", "feeding")
PROFILE_ENUMS = {
    "delivery_type": {"vaginal", "cesarean", "other"},
    "feeding_type": {"breast", "formula", "mixed"},
    "support_level": {"always", "sometimes", "rarely"},
}
DAILY = ("mood", "energy", "stress", "loneliness", "sleep_hours", "pain")
SUMMARY = ("days_recorded", "sleep_mean_3d", "sleep_mean_7d", "low_sleep_days_5d",
           "energy_slope_7d", "mood_slope_7d", "energy_mean_3d",
           "stress_mean_3d", "loneliness_mean_3d")


def number(value):
    """Return None for unknown/unusable data, not zero."""
    try:
        value = float(value)
        return value if isfinite(value) else None
    except (TypeError, ValueError, OverflowError):
        return None


def topic_set(profile):
    values = profile.get("support_topics")
    return set(v for v in values if isinstance(v, str) and v in TOPICS) if isinstance(values, list) else set()


def tags(item):
    return set(str(item.get("tags", "")).split("|")) & set(TOPICS)


def prior_feedback_by_item(history, feedback):
    """Only prior exposures supplied by the caller; unrated is unknown, not negative."""
    result = {}
    for row in history:
        fb = feedback.get(row.get("history_id")) or {}
        rating = number(fb.get("helpful"))
        if rating is not None and 1 <= rating <= 5:
            result.setdefault(str(row.get("recommendation_id")), []).append(rating)
    return result


def context(profile, checkins, as_of, prior_ratings=None, recently_shown=None):
    """checkins must be ordered oldest first, as_of a date. No identifiers in features."""
    profile = profile or {}
    rows = checkins[-7:]
    summary = analysis.summarize(rows)
    base = {}
    # Missing indicators preserve the distinction between 0 and unknown.
    def add(key, value):
        v = number(value)
        base[key] = 0.0 if v is None else v
        base[key + "_missing"] = int(v is None)

    for key in SUMMARY:
        value = summary.get(key)
        if key.endswith("_slope_7d"):
            field = key.split("_")[0]
            if sum(row.get(field) is not None for row in rows) < 2:
                value = None
        add(key, value)
    for key in DAILY:
        add("latest_" + key, rows[-1].get(key) if rows else None)
    try:
        days = (as_of - date.fromisoformat(profile.get("delivery_date", ""))).days
        add("days_postpartum", days if days >= 0 else None)
    except (TypeError, ValueError):
        add("days_postpartum", None)
    # Only today's context is used: yesterday's availability is not assumed.
    daily = rows[-1] if rows and rows[-1].get("checkin_date") == as_of.isoformat() else {}
    available = daily.get("available_minutes", profile.get("available_minutes"))
    add("available_minutes", available)
    support_now = daily.get("support_now")
    base["support_now"] = "yes" if support_now is True else "no" if support_now is False else "unknown"
    preference = daily.get("preferred_type")
    base["preferred_type"] = preference if preference in {"informational", "actionable"} else "any"
    focus = daily.get("focus_topic")
    base["focus_topic"] = focus if focus in TOPICS else "unknown"
    for key, values in PROFILE_ENUMS.items():
        value = profile.get(key)
        base[key] = value if isinstance(value, str) and value in values else "unknown"
    first = profile.get("first_child")
    base["first_child"] = "yes" if first is True else "no" if first is False else "unknown"
    topics = topic_set(profile) | ({focus} if focus in TOPICS else set())
    for t in TOPICS:
        base["topic_" + t] = int(t in topics)
    return {"base": base, "profile": profile, "summary": summary, "topics": topics,
            "recently_shown": set(recently_shown or ()), "prior_ratings": prior_ratings or {}, "available_minutes": available,
            "support_now": support_now, "preference": base["preferred_type"], "focus_topic": base["focus_topic"]}


def candidates(ctx, catalog, *, safety_blocked=False):
    """Shared non-clinical demo eligibility. Never interprets absent screening as clearance.
    The whole experimental route is restricted to fictional data by configuration.
    """
    if safety_blocked or not ctx["summary"]:
        return []
    needs = rules.identify_needs(ctx["summary"])
    result = []
    for item in catalog:
        if item.get("status") not in {"draft", "approved"} or item.get("eligibility") != "demo_candidate":
            continue
        if item.get("requires_support") not in {"true", "false"}:
            continue
        if item["requires_support"] == "true" and not (
                ctx["support_now"] is True or (ctx["support_now"] is None and
                    ctx["profile"].get("support_level") in {"always", "sometimes"})):
            continue
        duration = number(item.get("duration_minutes"))
        if duration is None or duration <= 0 or not tags(item):
            continue
        available = number(ctx.get("available_minutes"))
        if available is not None and (available < 0 or duration > available):
            continue
        if ctx["preference"] != "any" and item.get("recommendation_type") != ctx["preference"]:
            continue
        cat = item["category"]
        matched = ctx["topics"] & tags(item)
        if cat in needs:
            reason = needs[cat]
        elif ctx["focus_topic"] in tags(item):
            reason = "اخترتِ هذا الموضوع في تقييم اليوم"
        elif cat == "educational" and matched:
            reason = "اخترتِ هذا الموضوع ضمن المواضيع التي تحتاجين دعماً فيها"
        else:
            continue
        recent = item["recommendation_id"] in ctx["recently_shown"]
        score = 2.0 - float(recent)
        result.append((item, reason, score))
    return result


def item_features(ctx, item):
    base = dict(ctx["base"])
    iid = str(item["recommendation_id"])
    item_tags = tags(item)
    ratings = ctx["prior_ratings"].get(iid, [])
    base.update(recommendation_id=iid, category=item["category"],
                duration_minutes=float(item["duration_minutes"]),
                requires_support=int(item["requires_support"] == "true"),
                topic_overlap=len(ctx["topics"] & item_tags),
                recently_shown=int(iid in ctx["recently_shown"]),
                prior_rating_count=len(ratings),
                prior_rating_mean=float(mean(ratings)) if ratings else 0.0,
                prior_rating_missing=int(not ratings))
    for t in TOPICS:
        base["item_tag_" + t] = int(t in item_tags)
    return base

def explanation_codes(ctx, item):
    codes = []
    if number(ctx.get("available_minutes")) is not None:
        codes.append("time")
    if item.get("requires_support") == "true" and ctx.get("support_now") is True:
        codes.append("support")
    if ctx.get("preference") != "any":
        codes.append("preference")
    if ctx["topics"] & tags(item):
        codes.append("topic")
    return codes
