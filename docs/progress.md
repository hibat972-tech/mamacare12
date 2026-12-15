# Progress Tracker

**As of 15 December 2026.** Basis: terminal output (28 Nov), repository screenshot (29 Nov) the Drive export, and user-reported setup/terminal results on 12 Dec. Statuses reflect these records; the source code has not been independently audited.

## Completed

- [x] Git repository with `main` and `dev` branches, synchronized with the remote (28 Nov).
- [x] Python backend environment installed; eight tests passed on Windows (28 Nov).
- [x] Uvicorn served Swagger and the OpenAPI schema locally (28 Nov).
- [x] Research documents in Drive: related-work summary, recommender research, context summary, dataset draft, competitor comparison and monthly plan.
- [x] Activity catalog workbook with 10 example entries (status: draft, pending specialist approval).
- [x] ER diagram file (review against the implemented schema is an open task).

## Infrastructure milestones (12 Dec)

- [x] Adopted Flutter + Supabase + FastAPI; development project `rafiqa-dev` created on Supabase.
- [x] Executed demo SQL and confirmed `mother_profiles` and `daily_checkins` exist.
- [x] Initial RLS configuration checked by user; cross-account enforcement remains untested.
- [x] Configured local environment; `git check-ignore backend/.env` confirmed ignored.
- [x] Started local `app.supabase_demo` via Uvicorn; Swagger and OpenAPI returned HTTP 200.
- [x] Supabase test-user password login returned HTTP 200 after correcting input.
- [x] Authenticated FastAPI `/demo/summary` returned HTTP 200 with zero records and null averages, demonstrating the initial read path.
- [x] Documentation update pushed to `dev` (commit `7756b36`, 13 files). This release is a local package, not pushed.

## Mobile application and integration milestones (14-15 Dec)

Checked by running the code on the developer's own machine with a separate Supabase test project (`rafiqa-test`) and fictional accounts.

- [x] Backend merged into one FastAPI application (`app.main`); 20 pytest tests pass.
- [x] `backend/tests/check_rls_manual.py`: 7 of 7 checks pass (own data readable and writable; another account reads no rows and cannot modify or insert; out-of-range value rejected by the database; no token gives no access).
- [x] Flutter (3.50.3) runs in Chrome; registration, sign-in and the account choice screen work.
- [x] Mother profile saved to and read back from `mother_profiles`; consent fields added by `003_profile_consent.sql`.
- [x] Daily check-in saved to `daily_checkins` (one per day, updated when saved again).
- [x] `GET /recommendations/today` returns rule-based suggestions with reasons for the signed-in mother's own check-ins; the app displays them.
- [x] Seven-day progress charts read from `daily_checkins`.
- [x] Wireframes and a run guide added to `docs/`.
- [x] Backend records each shown suggestion (`recommendation_history`) and stores feedback (`POST /feedback`); 30 pytest tests pass (the new routes are tested with a fake Supabase client; the live database path is not yet tested).

Not verified: Docker build, the same checks on the team project `rafiqa-dev`, any claim about the team's own environment, and the draft migration `002` (not applied).

## Open Tasks

**Backend and infrastructure**

- [ ] Confirm the repository is private and every team member has access (D7).
- [ ] Review old Docker catalog path if retained; test reproducible FastAPI startup.
- [ ] Reconcile final Supabase migration and test two-account read/write isolation, unauthenticated access and invalid tokens.
- [ ] Finalize Supabase Auth integration, profile/consent contract and protected FastAPI tests; integrate approved recommendation workflow.

**App**

- [ ] Each member to run the app on Chrome with the run guide; provisional value lists of the profile form need team approval.
- [ ] EPDS screens and the safety pathway (specialist input needed).

**Research and governance**

- [ ] Reconcile the input/output dictionary and the schema with team decisions.
- [ ] Confirm source details, catalog mapping, clinical review and the approval process.
- [ ] Obtain the required ethics approval before any real data collection.

## Evaluation Status

Reported metrics are synthetic results from D3. No real-user study has been conducted and clinical effectiveness has not been evaluated.
