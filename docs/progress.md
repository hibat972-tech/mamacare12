# Progress Tracker

**As of 12 December 2026.** Basis: terminal output (28 Nov), repository screenshot (29 Nov) the Drive export, and user-reported setup/terminal results on 12 Dec. Statuses reflect these records; the source code has not been independently audited.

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
- [ ] Confirm Flutter end-to-end status and actual database write/read results; no fresh terminal transcript for this step is included in this release.

## Open Tasks

**Backend and infrastructure**

- [ ] Confirm the repository is private and every team member has access (D7).
- [ ] Review old Docker catalog path if retained; test reproducible FastAPI startup.
- [ ] Reconcile final Supabase migration and test two-account read/write isolation, unauthenticated access and invalid tokens.
- [ ] Finalize Supabase Auth integration, profile/consent contract and protected FastAPI tests; integrate approved recommendation workflow.

**App**

- [ ] Verify the latest Flutter code and each member's development setup.

**Research and governance**

- [ ] Reconcile the input/output dictionary and the schema with team decisions.
- [ ] Confirm source details, catalog mapping, clinical review and the approval process.
- [ ] Obtain the required ethics approval before any real data collection.

## Evaluation Status

Reported metrics are synthetic results from D3. No real-user study has been conducted and clinical effectiveness has not been evaluated.
