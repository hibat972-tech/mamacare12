# Input and output specification

Draft based on D5 (8 Dec 2026, pp. 1–7). See [dictionary](data_dictionary.md) for exact types. Do not treat this as proof of implemented endpoints.

## Inputs

| Group | Fields |
|---|---|
| Account/profile | email, password, delivery_date, delivery_type, first_child, feeding_type, support_level, support_topics, restrictions, consent_version, consent_at |
| Daily check-in | checkin_date, mood, energy, sleep_hours, stress, loneliness, pain, main_issue, note |
| Recommendation feedback | tried, helpful, suitable, reason, rated_at; link to shown recommendation event (proposed explicit ID) |
| EPDS safety | answers (10 scored integers), taken_at |
| Catalog (team-owned) | recommendation_id, category, content_ar, tags, eligibility_rules, status, reviewed_by, reviewed_at |

## Processing

1. Validate and authorize input; record consent before collecting health data.
2. Calculate summary from recent check-ins oldest to newest; ignore missing values in averages.
3. Evaluate the separately approved safety pathway and prioritize it over ordinary ranking.
4. Identify support needs, exclude unapproved/ineligible candidates, rank the remaining items, apply repetition control and return explanations.
5. Store exposure history and subsequent feedback for evaluation.

## Outputs

| Output | Fields / behavior |
|---|---|
| Daily summary | days_recorded, sleep_mean_3d, sleep_mean_7d, low_sleep_days_5d, energy_slope_7d, mood_slope_7d, energy_mean_3d, stress_mean_3d, loneliness_mean_3d |
| Suggestions | Up to 3, ordered by score; recommendation_id, category, content_ar, reason, score, engine_version. Empty list if no need detected. |
| Trends | Mood, energy, sleep from stored check-ins |
| EPDS result | total_score, item10_flag, cutoff_reached (nullable), safety_mode |
| Stored history | mother_id, recommendation_id, shown_at, rank, reason_text, engine_version; feedback and safety events linked to the appropriate record |

Score is an internal ranking value, not a clinical probability. Show reasons in Arabic. Never use EPDS to diagnose or as an ordinary ranking target. Final screening workflow, threshold and urgent referral text require specialist approval.

## Open contract decisions

D5 defines 3/5/7 windows in terms of recent check-ins, although some names say `days`. Decide whether windows are observations or calendar days and align code/UI. The 5-hour sleep threshold is a prototype rule pending review. D4 mentions available time; D5 has no such field. Decide whether to add `available_minutes`. Reconcile earlier optional-skip design with required mood, energy, sleep in D5. Define remaining enums and restrictions before finalizing API.
