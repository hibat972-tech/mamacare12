# Data collection and management plan

Based on D2, D3 and D5. Status: draft; no authorization to collect real participant data.

| Stage | Data | Purpose |
|---|---|---|
| 1 | Scientific sources and catalog | Justify candidate inputs, support content and safety |
| 2 | Synthetic user-day-item interactions | Test the pipeline; D5 reports 200 simulated mothers × 14 days |
| 3 | Needs assessment survey | Understand preferences and barriers; not ranking labels |
| 4 | Specialist assessment of fictional cases and catalog | Validate content/eligibility; keep expert labels separate from user ratings |
| 5 | Approved pilot feedback | Observe feasibility and perceived usefulness of displayed suggestions |

## Public datasets

Search for maternal well-being and recommendation interaction datasets. Document population, collection method, columns, missingness, license, consent restrictions and target. A depression score is not recommendation helpfulness. No suitable public dataset has yet been confirmed in these supplied sources.

## Training record and labels

One row per mother, day and suggestion; use the D5 features listed in the dictionary. Store an exposure ID, timestamp, rank, engine version and context snapshot (proposed) to join feedback. Unshown/unrated items are not negative labels. Distinguish raw 1–5 helpfulness from the binary target. Do not use current feedback as a predictor. Keep text notes and identifiers outside initial training exports.

## Evaluation

Use a mother-disjoint train/test split, fitting preprocessing only on training data. Hold out validation mothers for tuning when data permits. Compute Precision@3 and NDCG@3 on comparable labeled candidate groups, documenting treatment of groups with fewer than 3 candidates or no positives. Compare against rule baseline. Real logs contain exposure/selection bias; do not assume unobserved relevance. Record missing feedback and coverage. Report synthetic and real results separately.

## Ethics and privacy

Obtain supervisor and relevant ethics approval before recruitment or collection. Use informed voluntary consent; define withdrawal, retention, deletion, restricted access and encrypted storage/transport. Store passwords as hashes. No real health records in GitHub, including private repositories. Do not publish identifiable screenshots or consent records. Confirm specialist safety and local support pathway before any pilot. The study is not a treatment trial unless separately designed and approved.

## Open decisions

Sample size and recruitment; eligibility and age range; survey wording; consent version; retention period; data export and secure storage location; missing data protocol; clinical review and pilot endpoints. Small pilot samples support feasibility, not generalizable model or clinical claims.
