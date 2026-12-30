"""Evaluate fictional ranking data with disjoint mother-level train/validation/test splits."""
import hashlib
import json
import sys
from pathlib import Path

import joblib
import numpy as np
import pandas as pd
import sklearn
from sklearn.ensemble import GradientBoostingClassifier
from sklearn.feature_extraction import DictVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import GroupShuffleSplit
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "backend"))
from app.services import context_features as cf, hybrid, rules

DATA = HERE / "data" / "synthetic_interactions.csv"
OUT = HERE / "models" / "ranker.joblib"
EXCLUDE = {"research_mother_id", "day", "rule_score", "helpful_label"}
CATEGORICAL = ["recommendation_id", "category", "delivery_type", "feeding_type", "support_level", "first_child", "support_now", "preferred_type", "focus_topic"]


def evaluate(df, score_col, k=3):
    precisions, ndcgs = [], []
    for _, group in df.groupby(["research_mother_id", "day"], sort=False):
        n = min(k, len(group))
        ranked = group.sort_values([score_col, "item_order"], ascending=[False, True]).head(n)
        actual = ranked["helpful_label"].to_numpy()
        ideal = np.sort(group["helpful_label"].to_numpy())[::-1][:n]
        discount = 1 / np.log2(np.arange(2, n + 2))
        idcg = float(np.dot(ideal, discount))
        precisions.append(float(actual.mean()))
        ndcgs.append(float(np.dot(actual, discount) / idcg) if idcg else 0.0)
    return {"precision@3": round(float(np.mean(precisions)), 4),
            "ndcg@3": round(float(np.mean(ndcgs)), 4), "groups": len(precisions)}


def records(df):
    return df.drop(columns=list(EXCLUDE | {"item_order"}), errors="ignore").to_dict("records")


def split(df):
    a, b = next(GroupShuffleSplit(n_splits=1, test_size=0.4, random_state=42).split(
        df, groups=df["research_mother_id"]))
    train, rest = df.iloc[a].copy(), df.iloc[b].copy()
    v, t = next(GroupShuffleSplit(n_splits=1, test_size=0.5, random_state=43).split(
        rest, groups=rest["research_mother_id"]))
    return train, rest.iloc[v].copy(), rest.iloc[t].copy()


def main():
    meta = json.loads(DATA.with_suffix(".json").read_text(encoding="utf-8"))
    catalog = rules.load_catalog()
    if (meta.get("synthetic_only") is not True or meta.get("feature_version") != cf.FEATURE_VERSION
            or meta.get("catalog_sha256") != hybrid.catalog_digest(catalog)):
        raise ValueError("Regenerate fictional data for this version first")
    df = pd.read_csv(DATA, dtype={c: str for c in CATEGORICAL})
    if len(df) != meta["rows"] or not set(df["helpful_label"].unique()) <= {0, 1}:
        raise ValueError("Invalid synthetic file")
    df["item_order"] = df["recommendation_id"].astype(int)
    train, val, test = split(df)
    groups = [set(x["research_mother_id"]) for x in (train, val, test)]
    assert not (groups[0] & groups[1] or groups[0] & groups[2] or groups[1] & groups[2])
    X_train, y_train = records(train), train["helpful_label"]
    models = {
        "logistic_regression": make_pipeline(DictVectorizer(sparse=False), StandardScaler(), LogisticRegression(max_iter=1000, random_state=42)),
        "gradient_boosting": make_pipeline(DictVectorizer(sparse=False), GradientBoostingClassifier(n_estimators=100, max_depth=3, random_state=42)),
    }
    validation = {"filtered_rules": evaluate(val, "rule_score")}
    test_results = {"filtered_rules": evaluate(test, "rule_score")}
    best = "filtered_rules"
    for name, model in models.items():
        model.fit(X_train, y_train)
        for dataset, results in ((val, validation), (test, test_results)):
            dataset["ml_score"] = model.predict_proba(records(dataset))[:, 1] - 0.15 * dataset["recently_shown"]
            results[name] = evaluate(dataset, "ml_score")
        if validation[name]["ndcg@3"] > validation[best]["ndcg@3"]:
            best = name
    report = {"synthetic_only": True, "feature_version": cf.FEATURE_VERSION,
              "catalog_sha256": hybrid.catalog_digest(catalog), "sklearn_version": sklearn.__version__,
              "selected_model": best, "selection": "highest validation NDCG@3; strict improvement over filtered rules",
              "split_mothers": dict(zip(("train", "validation", "test"), map(len, groups))),
              "dataset": meta, "validation": validation, "test": test_results}
    OUT.parent.mkdir(parents=True, exist_ok=True)
    if best != "filtered_rules":
        joblib.dump(models[best], OUT)
        report["model_sha256"] = hashlib.sha256(OUT.read_bytes()).hexdigest()
    else:
        # Invalidate any old model through the manifest, without deleting user files.
        report["model_sha256"] = None
    OUT.with_suffix(".json").write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))
    print("Ranking experiment only; selected by validation, not the final test.")


if __name__ == "__main__":
    main()
