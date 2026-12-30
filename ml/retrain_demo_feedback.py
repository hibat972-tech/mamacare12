"""Train a SHADOW ranker from a reviewed fictional feedback export, never deployed automatically."""
import argparse
import json
from pathlib import Path
import joblib
import pandas as pd
from sklearn.feature_extraction import DictVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.pipeline import make_pipeline
from sklearn.preprocessing import StandardScaler
from train_ranker import CATEGORICAL, evaluate, records, split
from prepare_demo_feedback import PREPARED, cf, hybrid, rules

def train_shadow(df):
    if df.research_mother_id.nunique() < 10 or len(df) < 60:
        raise ValueError("Need at least 10 fictional users and 60 labeled exposures for a technical smoke experiment; not a research sample-size calculation.")
    df = df.copy()
    df["item_order"] = df["recommendation_id"].astype(int)
    train, val, test = split(df)
    if any(set(x.helpful_label.unique()) != {0,1} for x in (train,val,test)):
        raise ValueError("Both label classes are required in all user-disjoint partitions.")
    pipeline = make_pipeline(DictVectorizer(sparse=False), StandardScaler(),
                             LogisticRegression(max_iter=1000, random_state=42))
    pipeline.fit(records(train), train.helpful_label)
    report = {}
    for name, partition in (("validation", val), ("test", test)):
        partition["score"] = pipeline.predict_proba(records(partition))[:,1] - .15 * partition["recently_shown"]
        report[name] = {"filtered_rules": evaluate(partition,"rule_score"), "shadow_logistic": evaluate(partition,"score"),
                        "mothers": int(partition.research_mother_id.nunique())}
    return pipeline, report

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fictional-only", action="store_true", required=True)
    args = parser.parse_args()
    meta = json.loads(PREPARED.with_suffix(".json").read_text(encoding="utf8"))
    if meta.get("synthetic_only") is not True or meta.get("source") != "fictional-demo-feedback" or meta.get("feature_version") != cf.FEATURE_VERSION or meta.get("catalog_sha256") != hybrid.catalog_digest(rules.load_catalog()):
        raise SystemExit("Prepared dataset is not compatible. Run prepare_demo_feedback first.")
    df = pd.read_csv(PREPARED, dtype={c:str for c in CATEGORICAL})
    if len(df) != meta["rows"] or not set(df.helpful_label.unique()) <= {0,1}:
        raise SystemExit("Prepared data invalid.")
    try:
        model, report = train_shadow(df)
    except ValueError as e:
        raise SystemExit(str(e)) from e
    out = Path(__file__).resolve().parent / "models" / "feedback_shadow.joblib"
    out.parent.mkdir(exist_ok=True)
    joblib.dump(model, out)
    out.with_suffix(".json").write_text(json.dumps({
        "shadow_only": True, "synthetic_only": True, "source": "fictional-demo-feedback",
        "warning": "Observed-rated exposure subset; selection bias; not clinical evidence; not served by FastAPI.",
        "feature_version": cf.FEATURE_VERSION, "metrics": report,
    }, indent=2), encoding="utf8")
    print(json.dumps(report, indent=2))
    print("Shadow model saved; production/demo ranker.joblib was NOT replaced.")

if __name__ == "__main__":
    main()
