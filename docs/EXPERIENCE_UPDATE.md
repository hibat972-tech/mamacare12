# MamaCare — Experience and Feedback Loop (development update)

This overlay is **incremental**: apply it after the existing ML and Content updates on `feature/ml-recommender`. The active model remains a fictional-data-only Logistic Regression / filtered-rules fallback. Do not use the demo for real mother data or publish it as a health service. Nothing here provides clinical approval.

## 1. Installation (Windows PowerShell)

Stop the backend and Flutter using Ctrl+C. In the repository root, run:

```powershell
cd C:\Desktop\graduation\mamacare12
git branch --show-current
git status
```

You should be on `feature/ml-recommender`, with the previous two updates already installed. Save or commit reviewed prior changes before replacing any files. Do not overwrite your local edits blindly; the overlay contains only affected files. It excludes `.env`, datasets, credentials, venv, model binaries, and Git history.

Download the new ZIP to Downloads, then from the repo root:

```powershell
Expand-Archive -LiteralPath "$HOME\Downloads\MamaCare_Experience_Update.zip" -DestinationPath . -Force
git status
git diff --stat
```

This changes your working tree on your current branch, not main or GitHub.

### Supabase: one-time migrations, in order

Open your existing **rafiqa-dev** project SQL Editor. Verify this is the intended fictional development database and obtain team agreement for the shared database changes. Use a backup if it contains anything important.

1. Confirm migrations **001, 003 and 004** are already applied (they were in the previously tested project).
2. Copy the full content of `supabase/migrations/005_context_and_feedback.sql` into a new SQL query and run.
3. Copy the full content of `supabase/migrations/006_demo_community.sql` into another query and run.
4. Expect success/no rows. Do **not** run the old draft 002 migration.
5. If API schema caches lag after a successful migration, run `notify pgrst, 'reload schema';` once and retry.

The SQL is additive except the tighter existing feedback ownership policy. It preserves old history and check-ins, and does not change existing passwords. These changes affect the shared development database independently of which Git branch you are using.

### Regenerate and train the fictional ranker

From the repository root, using the existing backend virtual environment:

```powershell
.\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements-ml.txt
.\backend\.venv\Scripts\python.exe ml/generate_synthetic.py
.\backend\.venv\Scripts\python.exe ml/train_ranker.py
cd backend
.\.venv\Scripts\python.exe -m pytest -q
```

The feature version is now `context-v2`, presentation version `content-v3`; the old dataset/model must be regenerated. Check `ml/models/ranker.json` for the selected model and metrics. If the model is missing or incompatible, the hybrid router reverts to the same reviewed-for-demo candidate filter and rule score, not an unfiltered ML result.

Keep the original Supabase settings in `backend/.env`; confirm these two lines:

```ini
RECOMMENDER_MODE=hybrid-demo
FICTIONAL_DATA_ONLY=true
```

Backend terminal:

```powershell
cd C:\Desktop\graduation\mamacare12\backend
.\.venv\Scripts\Activate.ps1
python -m uvicorn app.main:app --reload
```

Open http://127.0.0.1:8000/health and http://127.0.0.1:8000/docs.

Flutter terminal:

```powershell
cd C:\Desktop\graduation\mamacare12\mobile
flutter pub get
flutter analyze
flutter run -d chrome --web-port 5000 --dart-define=SUPABASE_URL=YOUR_EXISTING_URL --dart-define=SUPABASE_KEY=YOUR_EXISTING_PUBLISHABLE_KEY --dart-define=API_URL=http://127.0.0.1:8000
```

Replace the two placeholders with your existing Supabase project URL and **publishable** key; never put a service role key in Flutter.

## 2. What was implemented

- All 24 recommendations now have English and Arabic titles/content. API `?lang=ar|en` selects presentation, including reasons. IDs stay stable; the new content version isolates earlier ratings. Existing medical-information sources remain internal; translations and information cards are still drafts.
- Today's optional time budget, available helper, preferred activity/information type, focus topic; current-day fields are not assumed from previous days. Explicit no-helper excludes items requiring support. Time/presentation constraints are demo filters, not clinical safety evaluation.
- Plan progress based on saved `tried` or `read` feedback; suitability feedback is separate from helpfulness. Up to three selected ideas; no obligation or score for the mother.
- Weekly descriptive insights compare the last seven calendar days to the preceding seven days (minimum two observations per metric per period). No clinical interpretation.
- Knowledge library: six draft informational cards from the existing catalog and three short nonclinical editorial support texts. Topic filters are local; sources retained internally, no free-form generated health advice.
- A separate support screen with limitations and professional-help guidance. EPDS endpoint validates invalid input; the clinical questionnaire remains experimental and is **not** exposed as a clinical tool.
- Shared, unsegmented community in Supabase with posts and replies, all ordered by recency. Posts/replies require human approval before others see them; a user can see their own pending/rejected/hidden messages. No private messaging, health profile linkage in the feed, emails, search by condition or algorithmic segmentation. Report hides for the reporter; team reviews reports, and users can delete their own messages. Deleting a root post also deletes its replies. A basic contact/link check and throttling are not substitutes for production moderation.
- Get recommendations with verified user token; immutable-first-exposure metadata keyed by user/day/item/content version, model/feature/catalog version, rank, first presentation language and score; optional feature snapshot only for accounts opting into fictional research. Previous incompatible content feedback is not used for v3 personalization.
- Opt-in is optional in profile editing. Turning it off prevents future feature captures and future exports, including old exposures. It does not automatically erase historical snapshots or exports; manage deletion with the authorized project team. This demo consent is not real research consent.
- Separate offline feedback preparation, shadow training and local research dashboard. No live retraining, no automatic model promotion, no production service-role credentials. In this development architecture, own-history inserts are client-authorized; snapshots should not be trusted as tamper-proof real research evidence. Production needs server-only logging, access/retention/deletion policy, consent and approved evaluation.

## 3. Community test and moderation

Use two **fictional** accounts with completed profiles in the same dev project.
1. Account A writes a harmless fictional message in the general community.
2. A sees the pending post; B does not see it.
3. In Supabase SQL Editor use `supabase/research/community_moderation.sql` SELECT query. Review message. For a suitable message, replace 123 in the commented UPDATE with the actual verified post ID and run only that UPDATE.
4. Refresh A and B. Both see the approved message, with only generic author labels. No actual identity displayed.
5. B submits a reply; repeat approval. Test reporting (the item disappears for B, report enters moderator queue) and own-delete.
6. Check unauthenticated users cannot execute community RPCs; authenticated direct SELECT of underlying tables should fail. A cannot delete B's post. Moderation is SQL-team-only in this version. There is no guaranteed real-time moderator or emergency support.

No real users should be invited before the research, moderation and security review. Disable existing public registration or otherwise restrict the development project to authorized fictional testers before hosting. Do not expose the SQL editor or researcher credentials.

## 4. Feedback data and local researcher dashboard

Existing user feedback is application personalization data. Optional fictional training captures are separate. Edit profile and tick demo research opt-in **before** generating a new recommendation (new exposure day/item). Rate some cards.

Only authorized team members may execute `supabase/research/export_demo_feedback.sql` in the SQL Editor and export its result as CSV named `ml/data/demo_feedback.csv`. The SQL returns versioned opted-in snapshots with per-export pseudonymous group IDs and no explicit account identifiers or community data. Pseudonyms do not make data anonymous. Keep the export private and local.

From repo root:

```powershell
.\backend\.venv\Scripts\python.exe ml/research_dashboard.py --fictional-only
Start-Process .\ml\reports\research_dashboard.html
```

The dashboard can run even before an export; feedback counts are zero until exported. It shows counts/coverage, mean ratings, categories (minimum five rated observations) and saved offline ranking metrics.

For **fictional testing only**, after obtaining a compatible opt-in export:

```powershell
.\backend\.venv\Scripts\python.exe ml/prepare_demo_feedback.py --fictional-only
.\backend\.venv\Scripts\python.exe ml/retrain_demo_feedback.py --fictional-only
.\backend\.venv\Scripts\python.exe ml/research_dashboard.py --fictional-only
```

Ratings 4–5 are positive, 1–2 negative, 3 neutral and missing excluded from training. This is a proposed test label definition, not a medical usefulness measure. Later outcomes are never features. Minimum 10 groups and 60 labeled exposures is a software smoke-test guard, not research sample-size guidance. The shadow model is written to `feedback_shadow.joblib` and cannot be loaded by the serving manifest checker. Validation/test groups are mother-disjoint, metrics computed **only on previously rated exposures**; selection bias remains and these are not comparable to fully generated candidate-group metrics. No actual mother data has been collected or trained on. The real-data path requires approved design, consent, trustable event logging, research review, representative sample and independent evaluation.

## 5. Verification checklist

- Backend health works and `/recommendations/today?lang=en` returns English `title/content/reason`; Arabic returns Arabic.
- Choose English at app launch; confirm category, title, content, reasons, stars, plan, library and all new screens are English (community posts are original user text).
- With time set to 2 minutes, recommendations do not exceed 2 minutes. Explicit no helper excludes activities requiring one. Preferred informational excludes activities. Zero time can return no matches.
- Feedback saves and survives reopening; tried/read progress updates; suitability persists.
- Profile opt-in off at exposure gives NULL feature_snapshot; on at a new exposure gives a feature-only snapshot. Existing records do not retroactively generate snapshots.
- Weekly data and empty states render correctly.
- Two-account community test as above; pending/rejected posts not visible to others.
- Full pytest suite and `flutter analyze` on user's machine; verify mobile behavior at narrow and wide widths.

Reference environment: 300 generated fictional profiles, 6,300 simulated days, 5,449 candidate-containing days, 33,940 rows. Validation NDCG@3: filtered rules 0.4928, LR 0.5902, GB 0.5849. Selected LR by validation; test LR NDCG@3 0.5920 and precision@3 0.4926. This is a new simulation, not comparable directly to prior context-v1 results. Existing artifact is regenerated locally, not shipped.

Python compile, full synthetic pipeline, 27 unittest tests (including old hybrid/content + new regression and shadow smoke), and local dashboard generation were exercised in the preparation environment. Pytest could not be installed there; Flutter/Dart SDK and a live Supabase database were unavailable. Full legacy pytest, Flutter analysis/build, and SQL migrations/RPC tests remain local verification steps. No changes were made directly to GitHub or the Supabase project.

Do not merge into main until the team reviews the diff and these tests pass.
