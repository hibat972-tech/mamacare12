"""Fictional user–day–item interactions; not real evidence or medical data."""
import csv
import json
import sys
from datetime import date, timedelta
from pathlib import Path

import numpy as np
import pandas as pd

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(ROOT / "backend"))
from app.services import context_features as cf, hybrid, rules

SEED = 42
N_MOTHERS = 300
DAYS = 21
OUT = HERE / "data" / "synthetic_interactions.csv"


def sigmoid(x):
    return 1 / (1 + np.exp(-x))


def main():
    rng = np.random.default_rng(SEED)
    catalog = rules.load_catalog()
    rows = []
    eligible_days = 0
    anchor = date(2026, 1, 1)
    # Arbitrary item effects, not estimated clinical benefit.
    item_bias = {r["recommendation_id"]: rng.normal(0, 0.35) for r in catalog}
    for m in range(N_MOTHERS):
        base_sleep = rng.normal(5.2, 1.5)
        base_energy = rng.normal(2.8, 1.1)
        base_lonely = rng.normal(3.2, 1.1)
        base_stress = rng.normal(3.3, 1.2)
        preferred_duration = rng.choice([3, 5, 10, 15, 30])
        profile = {
            "delivery_date": (anchor - timedelta(days=int(rng.integers(5, 300)))).isoformat(),
            "delivery_type": str(rng.choice(["vaginal", "cesarean", "other"])),
            "first_child": bool(rng.integers(2)),
            "feeding_type": str(rng.choice(["breast", "mixed", "formula"])),
            "support_level": str(rng.choice(["always", "sometimes", "rarely"])),
            "support_topics": [str(t) for t in rng.choice(cf.TOPICS, size=int(rng.integers(1, 5)), replace=False)],
            "available_minutes": None,
        }
        checks, exposures = [], []
        for d in range(DAYS):
            as_of = anchor + timedelta(days=d)
            def scale(base):
                return int(np.clip(np.rint(rng.normal(base, 0.8)), 1, 5))
            checks.append({"checkin_date": as_of.isoformat(), "mood": scale(3.0),
                           "energy": scale(base_energy), "sleep_hours": round(float(np.clip(rng.normal(base_sleep, 1.1), 0, 14)), 1),
                           "stress": scale(base_stress), "loneliness": scale(base_lonely),
                           "pain": int(rng.integers(0, 11)),
                           "available_minutes": int(rng.choice([3, 5, 10, 15, 30])),
                           "support_now": bool(rng.integers(2)),
                           "preferred_type": str(rng.choice(["any", "informational", "actionable"])),
                           "focus_topic": str(rng.choice(cf.TOPICS))})
            # Simulate the prior three days of shown-item feedback, excluding current-day labels.
            prior = [e for e in exposures if d - 3 <= e["day"] < d]
            ratings = {}
            for e in prior:
                if e["rating"] is not None:
                    ratings.setdefault(e["id"], []).append(e["rating"])
            ctx = cf.context(profile, checks, as_of, ratings, {e["id"] for e in prior})
            eligible = cf.candidates(ctx, catalog)
            if not eligible:
                continue
            eligible_days += 1
            generated = {}
            for item, _, baseline in eligible:
                f = cf.item_features(ctx, item)
                iid = item["recommendation_id"]
                # Synthetic preference function provides item-level variation. It is not
                # a statement about a mother's needs or a health outcome.
                penalty = abs(float(item["duration_minutes"]) - preferred_duration) / 15
                logit = (-0.75 + 0.9 * f["topic_overlap"] - 0.5 * penalty
                         + item_bias[iid] - 0.35 * f["recently_shown"])
                if f["prior_rating_count"]:
                    logit += 0.3 * (f["prior_rating_mean"] - 3)
                helpful = int(rng.random() < sigmoid(logit + rng.normal(0, 0.4)))
                generated[iid] = int(rng.choice([4, 5] if helpful else [1, 2, 3]))
                rows.append({"research_mother_id": m, "day": d, **f,
                             "rule_score": baseline, "helpful_label": helpful})
            # Only recommendations chosen by the simulated exposure policy enter future feedback.
            chosen = sorted(eligible, key=lambda it: (-it[2], int(it[0]["recommendation_id"])))[:3]
            for item, _, _ in chosen:
                iid = item["recommendation_id"]
                exposures.append({"day": d, "id": iid,
                                  "rating": generated[iid] if rng.random() < 0.7 else None})
    OUT.parent.mkdir(parents=True, exist_ok=True)
    pd.DataFrame(rows).to_csv(OUT, index=False)
    meta = {"synthetic_only": True, "seed": SEED, "mothers": N_MOTHERS,
            "simulated_days": N_MOTHERS * DAYS, "eligible_days": eligible_days, "rows": len(rows),
            "feature_version": cf.FEATURE_VERSION, "catalog_sha256": hybrid.catalog_digest(catalog)}
    OUT.with_suffix(".json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(json.dumps(meta, indent=2))
    print("Generated fictional data. No real-world efficacy claims.")


if __name__ == "__main__":
    main()
