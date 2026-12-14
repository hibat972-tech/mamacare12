# Input and Output Specification

This specification defines the functional contract between Flutter, Supabase and the FastAPI service. It is based on D5 (8 Dec 2026, pp. 1–7). Exact field types are in the [data dictionary](data_dictionary.md).

## Inputs

| Group | Fields |
|---|---|
| Account and profile | email, password (Supabase Auth only), delivery_date, delivery_type, first_child, feeding_type, support_level, support_topics, restrictions, available_minutes (proposed), consent_version, consent_at |
| Daily check-in | checkin_date, mood, energy, sleep_hours, stress, loneliness, pain, main_issue, note |
| Recommendation feedback | tried, helpful_rating, suitable, reason, rated_at; linked to the shown-recommendation event through an explicit exposure ID |
| EPDS safety | answers (10 scored integers), taken_at |
| Catalog (team-owned) | recommendation_id, category, content_ar, tags, eligibility_rules, status, reviewed_by, reviewed_at |

## Processing

1. Validate and authorize the input. Record consent before collecting any health data.
2. Compute the summary from recent check-ins, ordered oldest to newest. Missing values are excluded from averages.
3. Evaluate the approved safety pathway. It takes priority over ordinary ranking.
4. Identify support needs, exclude unapproved and ineligible candidates, rank the remaining items, apply repetition control and attach explanations.
5. Store the exposure history and the subsequent feedback for evaluation.

## Outputs

| Output | Fields and behavior |
|---|---|
| Daily summary | days_recorded, sleep_mean_3d, sleep_mean_7d, low_sleep_days_5d, energy_slope_7d, mood_slope_7d, energy_mean_3d, stress_mean_3d, loneliness_mean_3d |
| Suggestions | Up to 3, ordered by score: recommendation_id, category, content_ar, reason, score, engine_version. Include exposure_id for each persisted suggestion. Return an empty list when no need or eligible candidate is detected; safety guidance takes priority. |
| Trends | Mood, energy and sleep from stored check-ins |
| EPDS result | total_score, item10_flag, cutoff_reached (nullable), safety_mode |
| Stored history | exposure_id, mother_id, recommendation_id, shown_at, rank, reason_text, engine_version; feedback and safety events are linked to the corresponding record |

`score` is an internal ranking value, not a clinical probability. Reasons are shown to the mother in Arabic. The EPDS is a safety instrument only: it is never used to diagnose and never serves as a ranking target. The screening workflow, threshold and urgent-referral text require specialist approval.

## Contract Decisions

| Topic | Issue | Proposed resolution |
|---|---|---|
| Window definition | D5 defines the 3/5/7 windows over recent check-ins, while field names use `d` (days) | Proposed: latest N check-ins for D5-compatible summary fields, with observation count and actual date span; calendar-week trends use the last seven calendar dates. Confirm before publishing |
| Low-sleep threshold | The 5-hour threshold is a prototype rule | Keep it as a configurable parameter; finalize after specialist review |
| Available time | D4 mentions available time; D5 has no such field | Add optional `available_minutes` to the profile, aligned with survey question Q06 |
| Required check-in fields | An earlier design allowed skipping any field; D5 requires mood, energy and sleep | D5 requires mood, energy and sleep; the demo currently permits nulls. Proposed target: permit partial check-ins and label missing data; confirm with the team before migrating |
| Enumerations | `delivery_type`, `feeding_type`, `support_topics`, `restrictions` and `main_issue` have no final value sets | Define the enumerations before the API contract is published |

## Service ownership and implementation status

- Supabase Auth owns registration, login, confirmation and sessions. Flutter sends a user access token to FastAPI. The server derives `mother_id` from the verified identity, never from a caller-supplied ID.
- Supabase Data API supports own-profile and own-check-in operations under RLS. FastAPI owns safety, analysis, recommendation selection and server-controlled exposure creation. Feedback can be submitted through an authorized API; catalog review is restricted to authorized staff.
- Demonstrated endpoints: `GET /health` and authenticated `GET /demo/summary`. The latter returns `days_recorded`, `mood_mean`, `energy_mean`, `sleep_mean`, `mode`; it is not the full summary contract above.
- Proposed future routes (not implemented by this document): `GET /v1/summary`, `POST /v1/recommendations`, `POST /v1/feedback`, and a separate screening workflow after approval. Use 401 for missing/invalid session, 403 for forbidden operations, 422 for invalid fields, and 503 for unavailable dependencies. Never return another user's health data.
- Exact enums, timezone, consent handling and partial check-in policy remain subject to team approval. See [dictionary](data_dictionary.md).
