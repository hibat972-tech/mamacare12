# Data dictionary

Source: D5 pp. 1–7. Required means required in the draft; nullable optional values are not zero. All health records are sensitive. Passwords must be hashed, never logged or exported to ML.

## Account and profile

| Field | Type | Required | Values / meaning |
|---|---|---|---|
| email | text | yes | unique login identifier |
| password | text input | yes | stored only as hash |
| delivery_date | date | yes | birth date; validate future date policy |
| delivery_type | text | no | enum TBD |
| first_child | boolean | no | true/false |
| feeding_type | text | no | enum TBD |
| support_level | text | yes | always/sometimes/rarely |
| support_topics | list of text | yes | allowed topics TBD |
| restrictions | text | no | sensitive; structure TBD |
| consent_version | text | yes | approved consent version |
| consent_at | timestamp | yes | server-generated |

## Check-in

| Field | Type | Required | Values / meaning |
|---|---|---|---|
| checkin_date | date | yes | one per mother per day |
| mood | integer | yes | 1–5, low to high mood |
| energy | integer | yes | 1–5, low to high energy |
| sleep_hours | decimal | yes | 0–24 total hours |
| stress | integer | no | 1–5 low to high stress |
| loneliness | integer | no | 1–5 low to high loneliness |
| pain | integer | no | 0–10 |
| main_issue | text | no | free text vs enum TBD |
| note | text | no | restricted access and encryption; exclude from initial ML |

## Feedback and screening

| Field | Type | Required | Values / meaning |
|---|---|---|---|
| tried | boolean | no | true/false/unknown |
| helpful | integer | no | 1–5 raw rating |
| suitable | boolean | no | true/false/unknown |
| reason | text | no | optional sensitive feedback |
| rated_at | timestamp | no | set automatically when rated |
| answers | list of 10 integers | yes when EPDS taken | 0–3 each, scoring direction already applied per D5 |
| taken_at | timestamp | no in D5 | automatic; recommend required on persisted completed screening |

## Catalog

| Field | Type | Values |
|---|---|---|
| recommendation_id | integer | generated identifier; map workbook A-series separately |
| category | text | rest/emotional/social/educational (D5) |
| content_ar | text | Arabic wording |
| tags | list of text | optional |
| eligibility_rules | JSON | optional in D5; define safe defaults before deployment |
| status | text | draft/approved; approved only in production |
| reviewed_by | text | specialist identity stored privately as appropriate |
| reviewed_at | date | review date |

## Derived values and ML dataset

| Field | Type / role | Definition |
|---|---|---|
| days_recorded | integer | number of available check-ins |
| sleep_mean_3d, sleep_mean_7d | numeric | mean of latest 3/7 observations |
| low_sleep_days_5d | integer | number below 5h among latest 5; draft threshold |
| energy_slope_7d, mood_slope_7d | numeric | slope across recent 7 observations; positive = rising |
| energy_mean_3d, stress_mean_3d, loneliness_mean_3d | numeric | mean of available recent 3 observations |
| mother_id | split key | pseudonymous research ID; not a predictive feature by default |
| day | context | day index |
| recommendation_id | item key | candidate item |
| category | feature | item category |
| energy, loneliness, stress | features | day's ratings |
| sleep_mean_3d, low_sleep_days_5d | features | recent context |
| rule_score | baseline | rule engine score; decide separately whether to test as feature |
| helpful (ML) | binary target | 1 for raw helpful rating 4–5; 0 for 1–3; null if not rated |

Use `helpful_rating`/`helpful_label` as proposed distinct export names to prevent ambiguity. Define timezone, timestamps, missing-window behavior and minimum observations before finalizing. No clinical interpretation of these scales is implied.
