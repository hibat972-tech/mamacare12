> Historical guide for an earlier iteration. For the current context-v2/content-v3 update, migration 005/006, feature schema and new model results, see [Experience update](EXPERIENCE_UPDATE.md).

# MamaCare — Experimental hybrid recommender (feature/ml-recommender)

## Scope and safety

This feature is a **fictional-data engineering experiment**, not a validated health
recommendation system. It keeps the current Flutter screens, API response contract and
Supabase schema. All 24 original Arabic recommendations remain drafts; added durations,
tags and non-clinical eligibility metadata are engineering estimates for team review.
No advice was approved or clinically reviewed. The EPDS screens, persisted safety
events, specialist-approved safety rules, consent and ethical approval remain separate
unfinished milestones. The `safety_blocked` parameter demonstrates a blocking boundary in
unit tests; it is not yet connected to a real screening workflow. The demo flag is an
operator acknowledgement, not an automatic detector of fictional participant data.
**Do not deploy the legacy or hybrid demo to real mothers.**

## Apply the update

Use the local `feature/ml-recommender` branch based on commit `7f3ac06` and a clean
working directory. The delivered ZIP is an overlay of changed/new files, not a fresh
repository. Extract it into the root directory containing `backend/`, `mobile/`,
`catalog/`, `ml/` and `docs/`. Confirm overwrites of tracked files only after checking
that you are on the right branch. Existing `backend/.env`, database data and Flutter
screens are intentionally not included in the overlay.

Windows PowerShell (run from the repository root; change the ZIP path as needed):

```powershell
git branch --show-current
git status
Expand-Archive -LiteralPath "$HOME\Downloads\MamaCare_ML_Update.zip" -DestinationPath . -Force
git status
git diff --stat
```

## Install and train locally

Stop the running backend with Ctrl+C first. Leave the existing Supabase development
project and its migrations unchanged. Python 3.11+ is needed; training and serving
dependencies use the same pinned scikit-learn, NumPy, pandas and joblib versions.

```powershell
# Repository root; existing backend virtual environment
.\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements-ml.txt
.\backend\.venv\Scripts\python.exe ml/generate_synthetic.py
.\backend\.venv\Scripts\python.exe ml/train_ranker.py
```

The scripts generate `ml/data/synthetic_interactions.csv`, its manifest, and
`ml/models/ranker.joblib` (only when a model improves validation NDCG@3) plus its
JSON manifest. All generated datasets/models/manifests are ignored by Git. Train on
your own computer; do not load an untrusted joblib file. The manifest checks the
feature version, catalog digest, model digest and scikit-learn version; retrain after
changing the catalog. If validation does not beat rules, no model is enabled.

## Tests

```powershell
cd backend
.\.venv\Scripts\python.exe -m pytest -q
# Or run just the new tests with the Python standard library:
.\.venv\Scripts\python.exe -m unittest tests.test_hybrid -v
cd ..
```

The actual-model test runs after local training (it skips on a fresh checkout with no
model). Tests use mocked services; run live two-account RLS and feedback checks separately
using fictional records. We did not change the RLS policies or apply migrations.

## Enable the local experimental ranking

Keep the existing URL and publishable key in `backend/.env`. Append (or edit existing)
these values, exactly once:

```dotenv
RECOMMENDER_MODE=hybrid-demo
FICTIONAL_DATA_ONLY=true
```

Run the backend from the backend directory:

```powershell
cd backend
.\.venv\Scripts\python.exe -m uvicorn app.main:app --reload
```

Launch Flutter exactly as before with the same Supabase and API defines. Use a fictional
account with development consent (`dev-0`); the API reads the profile and recent check-ins
through the user's existing token. Open today's suggestions. In Swagger or the browser's
network inspector the response field `engine_version` identifies the path:
- `hybrid-demo-v1-logistic_regression` (or gradient_boosting): model used.
- `filtered-rules-demo-v1`: eligible-candidate rule fallback (missing/incompatible model or prediction failure).
- `rules-0.1`: original default algorithm.

The legacy mode remains the default. Disable the experiment by setting
`RECOMMENDER_MODE=rules` and `FICTIONAL_DATA_ONLY=false`, and restarting FastAPI.
The history and feedback endpoints retain their original structure. No UI edits or
database migrations are required. Existing migration 004 must already be applied
to save recommendation history and feedback.

## Feature contract (shared Python implementation)

`backend/app/services/context_features.py` constructs exactly the same feature names
and types during synthetic training and serving. Profile fields include derived days
postpartum, delivery type, first-child status, feeding type, support level and a binary
flag for each selected support topic. Daily fields include latest mood, energy, stress,
loneliness, sleep and pain. The existing analysis returns 3/5/7 **recent observation**
windows, not necessarily consecutive calendar days; slope is per observation, with
missing indicators for insufficient observations. Numerical values that are missing
have a separate missing indicator. `available_minutes` is reserved/unknown at runtime
and in training; the app does not yet collect it. Item fields include category, item ID,
estimated duration, practical-help requirement, tags, topic overlap, recent exposure,
and prior mean/count of ratings of that item. No personal identifier, full birth date,
email, password, free text, token or screening answer is a predictive feature.

The demo filters before ranking: only items marked `demo_candidate` with complete
non-clinical metadata, support/time constraints, and either applicable existing
rule-based need or an explicitly selected topic for educational items. The item tagged
`needs_review` is excluded. This is not clinical eligibility. Reasons remain grounded
in the existing rule or selected topic, not invented model explanations. ML cannot
introduce an item outside the candidate set. Scores are internal ranking quantities,
not probabilities of a medical outcome. Repeat exposure is penalized. Feedback from
previous exposures (roughly three UTC days) contributes only when present; unrated
items are unknown. Current integration uses the existing UTC recommendation history
window, whereas Flutter check-in dates are local; reconcile before release.

## Training/evaluation protocol

The simulator generates 300 fictional profiles over 21 days. It uses the same candidate
filter and feature builder, and creates hypothetical helpfulness labels for eligible
user/day/item combinations from an arbitrary noisy preference function. Past ratings
are simulated only for items shown by a specified policy and only from earlier days.
These labels are **not actual star ratings or clinical judgments**. The real proposed
target remains a rating of four/five stars vs one–three, with unrated unknown. No real
feedback export or automatic retraining is implemented. The model is chosen using
validation NDCG@3; held-out test results are diagnostic only. The comparison uses identical
eligible candidate sets for rules, logistic regression and gradient boosting; precision
is normalized by min(3, eligible count) and NDCG is 0 for groups with no positive labels.
Days with zero candidates are reported in the dataset manifest, not ranked. Groups are
split by mother; mothers with no eligible days have no dataset rows. Model remains
experimental even if it wins synthetic evaluation.

Reference run: 49,352 rows, 6,057 eligible simulated days of 6,300. Of 300 generated
mothers, 298 had at least one candidate; splits 178 train / 60 validation / 60 test.

| Model | Validation Precision@3 | Validation NDCG@3 | Test Precision@3 | Test NDCG@3 |
|---|---:|---:|---:|---:|
| Filtered rules | 0.3860 | 0.4504 | 0.3705 | 0.4267 |
| Logistic regression (selected) | 0.4793 | 0.5745 | 0.4694 | 0.5645 |
| Gradient boosting | 0.4769 | 0.5744 | 0.4620 | 0.5551 |

This is a new filtered-candidate synthetic experiment, not directly comparable to
earlier baseline numbers. Results are reproducible for the pinned environment and seed;
they neither validate medical advice nor measure real-world usefulness.

## Remaining work before real use

- Team approval of final feature schema and metadata; specialist review of every item
  and clinical constraints; implement and validate an approved safety-first workflow.
- Verify recommendation history ownership, duplicate exposure concurrency, rating
  timestamps, RLS and live Supabase integration; the current feedback table structure
  and write permissions are unchanged. Keep clinical data and identities out of ML exports.
- Obtain ethical approval, approved consent, governed collection and protected
  pseudonymous evaluation data before any real-user work.
- Validate against approved real data; consider missingness, exposure/selection bias,
  subgroup fairness and calibration. Retain rules unless validated improvement is demonstrated.
- Real deployment, Docker hybrid setup and Android/iOS testing remain out of scope.

## Commit

Inspect first; generated data and models should not appear in Git status. Commit only
the changed source, requirements, catalog, tests and documentation on your feature branch.

```powershell
git status
git add .gitignore README.md backend/.env.supabase.example backend/requirements-ml.txt backend/app/main.py backend/app/supabase_auth.py backend/app/services/context_features.py backend/app/services/hybrid.py backend/tests/test_hybrid.py catalog/recommendations_seed.csv ml/generate_synthetic.py ml/train_ranker.py ml/requirements.txt docs/ML_HYBRID_GUIDE.md
git diff --cached --stat
git commit -m "Add experimental context-aware hybrid recommender"
git push
```
