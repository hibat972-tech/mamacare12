# Database Design Review

Sources: D5 (data contract), D8 (original team ER diagram). The adopted platform is Supabase PostgreSQL. The following logical model adapts the existing documentation to Supabase Auth; it is not a transcription of the deployed schema or a replacement for D8 without team review.

## Target logical model

```mermaid
erDiagram
    AUTH_USERS ||--o| MOTHER_PROFILE : has
    MOTHER_PROFILE ||--o{ DAILY_CHECKIN : records
    MOTHER_PROFILE ||--o{ SCREENING : completes
    MOTHER_PROFILE ||--o{ RECOMMENDATION_HISTORY : receives
    RECOMMENDATION ||--o{ RECOMMENDATION_HISTORY : appears_in
    RECOMMENDATION_HISTORY ||--o| RECOMMENDATION_FEEDBACK : receives
    MOTHER_PROFILE ||--o{ SAFETY_EVENT : triggers
```

| Entity | Key / purpose | Status |
|---|---|---|
| `auth.users` | Managed Supabase UUID and credentials | Auth tested |
| `mother_profiles` | `mother_id` UUID referencing auth user | Demo table created |
| `daily_checkins` | Composite key: mother_id, checkin_date | Demo table created |
| `recommendations` | Reviewed catalog item ID and source references | Planned cloud table |
| `recommendation_history` | `exposure_id` UUID, mother_id, item ID, rank, reason, engine version and context | Planned |
| `recommendation_feedback` | Unique exposure_id FK; raw helpful_rating and other optional feedback | Planned |
| `screenings` | Authorized screening record and timestamp | Planned; clinical approval required |
| `safety_events` | Minimal restricted safety audit records | Planned; clinical approval required |

## Integrity and access

- Supabase manages email and passwords. No parallel app password table. Record approved consent version/time before real health data collection.
- Enforce unique daily records, range checks, foreign keys and consistent timestamps. Finalize partial check-in behavior, enum values and available-time field with the team.
- Enable RLS and least-privilege grants on every exposed table. Own-row policies use `auth.uid() = mother_id`; feedback ownership is checked via its exposure. Do not allow ordinary clients to approve catalog items or forge server-generated recommendation history.
- FastAPI verifies the user access token and reads using user-scoped authorization. Privileged writes, if required, need a separate narrowly scoped server-controlled mechanism and authorization tests.
- Protect `note`, `restrictions`, `reason`, screening and safety fields; confirm encryption, retention, deletion, audit and backup requirements before a pilot.
- Preserve catalog source IDs, review state, eligibility, and mapping of workbook categories. Missing eligibility information is not clearance.

## Migration and acceptance

`supabase/migrations/001_demo.sql` is the initial development migration; `db/schema.sql` is the earlier design and must be reconciled, not blindly executed against the cloud database. Compare the real migration, D8, Pydantic models, Flutter contract and ML export before adding new tables. Create incremental migrations and test on a separate synthetic environment. Confirm own-row reads/writes, two-account isolation, invalid/missing tokens, range checks, uniqueness, and server-only catalog/history operations. The two-account isolation and complete schema review are still pending.
