"""Generate a private, local aggregate HTML dashboard; never serves raw records."""
import argparse
from collections import Counter, defaultdict
from html import escape
import json
from pathlib import Path
from statistics import mean
from prepare_demo_feedback import EXPORT, load_export

HERE = Path(__file__).resolve().parent
OUT = HERE / "reports" / "research_dashboard.html"

def build(observations, synthetic=None, shadow=None):
    rated = [r for r in observations if r["rating"] is not None]
    def percentage(n, d): return f"{100*n/d:.1f}%" if d else "—"
    users = len({r["research_mother_id"] for r in observations})
    cards = [("Fictional opt-in accounts", users), ("Logged exposures", len(observations)),
             ("Rated exposures", len(rated)), ("Rating coverage", percentage(len(rated),len(observations))),
             ("Mean helpfulness", f"{mean(r['rating'] for r in rated):.2f}/5" if rated else "—"),
             ("Marked tried/read", percentage(sum(r["tried"] for r in observations),len(observations)))]
    buckets = defaultdict(list)
    for r in rated: buckets[r["category"]].append(r)
    rows = "".join(f"<tr><td>{escape(cat)}</td><td>{len(items)}</td><td>{mean(i['rating'] for i in items):.2f}</td></tr>"
                   for cat,items in sorted(buckets.items()) if len(items) >= 5)
    def table_report(report, names):
        if not report: return "<p>No experiment saved yet.</p>"
        out = []
        for partition in ("validation","test"):
            for name in names:
                item = report.get(partition,{}).get(name,{})
                if item:
                    out.append(f"<tr><td>{escape(partition)}</td><td>{escape(name)}</td><td>{float(item['precision@3']):.4f}</td><td>{float(item['ndcg@3']):.4f}</td></tr>")
        return '<table><tr><th>Split</th><th>Model</th><th>Precision@3</th><th>NDCG@3</th></tr>'+''.join(out)+'</table>'
    version = escape(str((synthetic or {}).get("selected_model","not trained")))
    return """<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>MamaCare • Research dashboard</title>
<style>
body{font:16px system-ui;background:#f6f2fa;color:#30283e;margin:0;padding:32px}main{max-width:1100px;margin:auto}
h1{font-size:34px;margin:0 0 10px}h2{font-size:21px;margin:28px 0 12px}
.grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(180px,1fr));gap:14px}
.card,section{background:white;padding:18px;border-radius:16px;box-shadow:0 4px 14px #4330530d}.value{font-size:30px;font-weight:700;color:#77578f}
table{width:100%;border-collapse:collapse}th,td{padding:11px;text-align:left;border-bottom:1px solid #eee}
small,p{color:#5f536c}section{margin-bottom:15px} .notice{border-left:4px solid #9976b3;padding-left:14px}
</style><main><h1>MamaCare Research</h1><p class="notice">Fictional development data only. Private aggregate report. No medical efficacy claims; no automatic model promotion.</p>
<h2>Feedback coverage</h2><div class="grid">""" + "".join(f'<div class="card"><small>{escape(key)}</small><div class="value">{escape(str(value))}</div></div>' for key,value in cards) + f"""
</div><h2>Rated categories</h2><section><table><tr><th>Category</th><th>Ratings</th><th>Mean / 5</th></tr>{rows}</table><p>Categories with fewer than 5 ratings are suppressed. Unrated is not negative.</p></section>
<h2>Synthetic offline ranking experiment</h2><section><p>Selected: {version}</p>{table_report(synthetic,["filtered_rules","logistic_regression","gradient_boosting"])}</section>
<h2>Fictional feedback shadow experiment</h2><section>{table_report((shadow or {}).get("metrics"),["filtered_rules","shadow_logistic"])}<p>Observed rated exposures only; selection bias remains. Different evaluation sets are not directly comparable.</p></section>
<p>Counts cover opt-in version-compatible exported exposures only, not all accounts. Do not publish this report with participant information.</p></main></html>"""

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--fictional-only", action="store_true", required=True)
    p.add_argument("--export", type=Path, default=EXPORT)
    args = p.parse_args()
    data = load_export(args.export) if args.export.exists() else []
    def manifest(name):
        path = HERE / "models" / name
        return json.loads(path.read_text(encoding="utf8")) if path.exists() else None
    OUT.parent.mkdir(exist_ok=True)
    OUT.write_text(build(data, manifest("ranker.json"), manifest("feedback_shadow.json")), encoding="utf8")
    print(f"Open private dashboard: {OUT}")

if __name__ == "__main__":
    main()
