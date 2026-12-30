"""Opt-in synthetic ranking. Never load an untrusted downloaded model."""
import hashlib
import json
import logging
import math
import os
from functools import lru_cache
from pathlib import Path

from app.services import context_features as features, rules

log = logging.getLogger(__name__)
ROOT = Path(__file__).resolve().parents[3]
DEFAULT_MODEL = ROOT / "ml" / "models" / "ranker.joblib"


def catalog_digest(catalog):
    return hashlib.sha256(json.dumps(catalog, sort_keys=True, ensure_ascii=False).encode()).hexdigest()


def enabled():
    return os.getenv("RECOMMENDER_MODE", "rules").strip().lower() == "hybrid-demo"


def research_only_enabled():
    return enabled() and os.getenv("FICTIONAL_DATA_ONLY", "").strip().lower() == "true"


@lru_cache(maxsize=2)
def _load(path, mtime, manifest_mtime):
    import joblib
    import sklearn
    manifest = json.loads(Path(path).with_suffix(".json").read_text(encoding="utf-8"))
    if (manifest.get("feature_version") != features.FEATURE_VERSION
            or manifest.get("synthetic_only") is not True
            or manifest.get("sklearn_version") != sklearn.__version__
            or manifest.get("model_sha256") != hashlib.sha256(Path(path).read_bytes()).hexdigest()):
        raise ValueError("Incompatible model or manifest")
    # Local artifacts produced by train_ranker.py only; joblib deserialization executes code.
    return joblib.load(path), manifest


def load_ranker(catalog):
    path = Path(os.getenv("RANKER_PATH") or DEFAULT_MODEL)
    try:
        model, manifest = _load(str(path.resolve()), path.stat().st_mtime_ns,
                                path.with_suffix(".json").stat().st_mtime_ns)
        if manifest.get("catalog_sha256") != catalog_digest(catalog):
            raise ValueError("Catalog changed; retrain locally")
        if manifest.get("selected_model") not in {"logistic_regression", "gradient_boosting"}:
            raise ValueError("No ML improvement on validation")
        return model, manifest
    except Exception as e:
        log.warning("Synthetic ranker unavailable (%s); using filtered rules", type(e).__name__)
        return None, None


def rank(ctx, catalog, *, safety_blocked=False, loaded=None, k=3):
    """Filter first, then score; fallback uses exactly the same eligible candidates."""
    eligible = features.candidates(ctx, catalog, safety_blocked=safety_blocked)
    if not eligible:
        return []
    model, manifest = loaded if loaded is not None else load_ranker(catalog)
    scores = None
    if model is not None:
        try:
            scores = [float(p[1]) for p in model.predict_proba(
                [features.item_features(ctx, item) for item, _, _ in eligible])]
            if len(scores) != len(eligible) or any(not math.isfinite(x) or not 0 <= x <= 1 for x in scores):
                raise ValueError("Bad predictions")
        except Exception as e:
            log.warning("Synthetic prediction failed (%s); using filtered rules", type(e).__name__)
            scores = None
    recs = []
    for i, (item, reason, rule_score) in enumerate(eligible):
        recent = item["recommendation_id"] in ctx["recently_shown"]
        score = rule_score if scores is None else scores[i] - 0.15 * int(recent)
        recs.append({**rules.presentation_fields(item), "reason": reason,
                     "score": round(score, 6),
                     "explanation_codes": features.explanation_codes(ctx, item),
                     "model_version": (manifest or {}).get("model_sha256", "")[:16] if scores is not None else "filtered-rules",
                     "engine_version": "filtered-rules-demo-v1" if scores is None else
                     "hybrid-demo-v1-" + manifest["selected_model"]})
    recs.sort(key=lambda r: (-r["score"], int(r["recommendation_id"])))
    return recs[:k]
