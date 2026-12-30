"""Offline preparation for explicitly volunteered fictional demo exports. No real data.
Do not point at raw SQL dumps. Missing/neutral ratings are NOT negative labels.
"""
import argparse
import csv
import json
import math
import sys
from datetime import date
from pathlib import Path
import pandas as pd

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "backend"))
from app.services import context_features as cf, hybrid, rules

EXPORT = HERE / "data" / "demo_feedback.csv"
PREPARED = HERE / "data" / "demo_feedback_prepared.csv"

def load_export(path):
    catalog = rules.load_catalog()
    by_id = {i["recommendation_id"]: i for i in catalog}
    digest = hybrid.catalog_digest(catalog)
    template = cf.item_features(cf.context({}, [], date.today()), catalog[0])
    allowed = set(template)
    observations, seen = [], set()
    with Path(path).open(encoding="utf-8-sig", newline="") as file:
        for row in csv.DictReader(file):
            if row.get("feature_version") != cf.FEATURE_VERSION or row.get("catalogue_hash") != digest:
                continue
            item = by_id.get(row.get("recommendation_id"))
            if not item or row.get("content_version") != item["content_version"]:
                continue
            try:
                features = json.loads(row["feature_snapshot"])
                if set(features) != allowed or features["recommendation_id"] != item["recommendation_id"] or features["category"] != item["category"]:
                    raise ValueError("Feature contract mismatch")
                for key, expected in template.items():
                    value = features[key]
                    if isinstance(expected, str):
                        if not isinstance(value, str) or len(value) > 40:
                            raise ValueError("Invalid categorical value")
                    elif not isinstance(value, (int,float)) or not math.isfinite(value):
                        raise ValueError("Invalid numeric value")
                for key, options in {
                    "delivery_type": cf.PROFILE_ENUMS["delivery_type"] | {"unknown"},
                    "feeding_type": cf.PROFILE_ENUMS["feeding_type"] | {"unknown"},
                    "support_level": cf.PROFILE_ENUMS["support_level"] | {"unknown"},
                    "first_child": {"yes","no","unknown"},
                    "support_now": {"yes","no","unknown"},
                    "preferred_type": {"any","informational","actionable"},
                    "focus_topic": set(cf.TOPICS) | {"unknown"},
                }.items():
                    if features[key] not in options:
                        raise ValueError("Unexpected category")
                uid = int(row["research_mother_id"])
                day = date.fromisoformat(row["exposure_day"]).isoformat()
                if uid <= 0: raise ValueError("Invalid research group")
                identity = (uid, day, item["recommendation_id"])
                if identity in seen: raise ValueError("Duplicate exposure")
                rating = int(row["helpful"]) if row.get("helpful","").strip() else None
                if rating is not None and not 1 <= rating <= 5:
                    raise ValueError("Invalid rating")
                baseline = float(row["baseline_score"])
                score = float(row["ranking_score"])
                if not math.isfinite(baseline) or not math.isfinite(score):
                    raise ValueError("Invalid score")
                seen.add(identity)
                observations.append({
                    "research_mother_id": uid, "day": day, **features, "rule_score": baseline,
                    "ranking_score": score, "rating": rating,
                    "tried": row.get("tried","").lower() in {"t","true","1"},
                    "suitable": row.get("suitable","").lower(),
                    "helpful_label": 1 if rating in (4,5) else 0 if rating in (1,2) else None,
                })
            except (KeyError, TypeError, ValueError, json.JSONDecodeError) as e:
                raise ValueError("Invalid export row; do not train until reviewed") from e
    return observations

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--fictional-only", action="store_true", required=True)
    p.add_argument("--export", type=Path, default=EXPORT)
    args = p.parse_args()
    records = load_export(args.export)
    labeled = [r for r in records if r["helpful_label"] is not None]
    if not labeled:
        raise SystemExit("No eligible rated fictional exposures. Nothing was written.")
    # Neither actual rating nor later attempted/suitable outcomes are model features.
    df = pd.DataFrame(labeled).drop(columns=["rating","tried","suitable","ranking_score"])
    df["helpful_label"] = df["helpful_label"].astype(int)
    df.to_csv(PREPARED, index=False)
    PREPARED.with_suffix(".json").write_text(json.dumps({
        "synthetic_only": True, "source": "fictional-demo-feedback", "feature_version": cf.FEATURE_VERSION,
        "catalog_sha256": hybrid.catalog_digest(rules.load_catalog()), "rows": len(df),
        "exposures": len(records), "mothers": df.research_mother_id.nunique(),
        "label_policy": "4-5 positive; 1-2 negative; 3/missing excluded",
    }, indent=2), encoding="utf8")
    print(f"Retained {len(labeled)} labeled exposures from {len(records)}. No live model changed.")

if __name__ == "__main__":
    main()
