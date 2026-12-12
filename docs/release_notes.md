# Documentation Release — 12 December 2026

Based on the team's uploaded `rafiqa_docs_final.zip` (13 Markdown files) and confirmed conversation milestones. The original research documents and citations are preserved; three files add architecture, transition guidance and release notes. This is a submission-ready documentation package for supervisor review, not a certification that the project, clinical content or research study is complete.

## Changes

- Adopted Supabase Auth and managed PostgreSQL with RLS; kept Flutter and FastAPI for the application and intelligent services.
- Updated logical data model, identity ownership, API contract, data protection, work plan and progress.
- Distinguished research identifiers from operational UUIDs, raw helpfulness from binary label, and observation windows from calendar trends.
- Retained the original literature review, evidence matrix, source index, competitor analysis and Arabic questionnaire without substantive changes.

## Decisions requiring confirmation

Partial check-ins (proposed optional fields versus D5 required fields); available minutes; final enums; timezone/window semantics; exposure ID and migration design; revised work allocation. Finalize with team/supervisor. Original references have not been independently reverified in this release; specialist review, ethics approval, hosting suitability, schema parity, write/isolation tests and full Flutter/ML integration remain open.

## Installation

Back up the existing `docs/` directory, then merge the enclosed `docs/` files into the repository. Preserve any unrelated assets, newer local edits or original research materials. Review `git status` and `git diff` before committing. Do not stage secrets or participant data. This package contains Markdown only; it does not alter SQL, Python, Flutter, or GitHub remotely.
