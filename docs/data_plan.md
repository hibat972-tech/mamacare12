# Data Collection and Management Plan

Based on D2, D3 and D5. Status: draft. No real participant data is collected until supervisor and ethics approval are obtained.

## Stages

| Stage | Data | Purpose |
|---|---|---|
| 1 | Scientific sources and catalog | Justify candidate inputs, support content and safety rules |
| 2 | Synthetic user–day–item interactions | Test the pipeline; D5 reports 200 simulated mothers × 14 days |
| 3 | Needs-assessment survey | Understand preferences and barriers; the answers are not ranking labels |
| 4 | Specialist assessment of fictional cases and the catalog | Validate content and eligibility; expert labels are kept separate from user ratings |
| 5 | Approved pilot feedback | Measure feasibility and perceived usefulness of the displayed suggestions |

## Public Datasets

The team searches for maternal well-being and recommendation-interaction datasets. Each candidate is documented with its population, collection method, columns, missingness, license, consent restrictions and target. A depression score does not measure recommendation helpfulness, so such datasets are not used as ranking labels. No suitable public dataset has been identified yet.

## Training Record and Labels

- **Granularity:** one row per exposure (mother, day and suggestion; distinguish repeat exposures by ID), using the D5 features listed in the [data dictionary](data_dictionary.md).
- **Exposure record:** each row stores an exposure ID, timestamp, rank, engine version and a context snapshot, which allows feedback to be joined to the exact suggestion shown.
- **Labels:** raw helpfulness (1–5) and the binary target (`helpful_label`) are kept as separate fields. Items that were not shown or not rated are not treated as negative labels.
- **Leakage control:** feedback from the current exposure is never used as a predictor.
- **Exclusions:** free-text notes, authentication UUIDs, tokens, credentials and direct identifiers are excluded from initial training exports.

## Evaluation

- Split train and test sets by mother, so no mother appears in both. Preprocessing is fitted on the training set only. When data permits, a separate group of validation mothers is held out for tuning.
- Metrics are Precision@3 and NDCG@3, computed on comparable labeled candidate groups. The treatment of groups with fewer than 3 candidates or with no positive item is documented with the results.
- Every trained model is compared against the rule baseline.
- Real logs contain exposure and selection bias, so unobserved items are not assumed to be relevant. Missing feedback and coverage are reported.
- Synthetic and real results are reported separately.

## Ethics and Privacy

- Supervisor and ethics approval are obtained before any recruitment or data collection.
- Participation is voluntary and based on informed consent. Withdrawal, retention, deletion, restricted access and encrypted storage and transport are defined in the consent document.
- Supabase Auth manages credentials; passwords and access tokens are never stored in application data or exported.
- Real health records are never stored in GitHub, including private repositories. Identifiable screenshots and consent records are never published.
- A specialist confirms the safety protocol and the local support pathway before any pilot.
- The study is a feasibility study. It is not a treatment trial unless one is separately designed and approved.

## Open Decisions

Sample size and recruitment; eligibility and age range; survey wording; consent version; retention period; data export and secure storage location; missing-data protocol; clinical review and pilot endpoints. A small pilot supports conclusions about feasibility only; it does not support generalizable model or clinical claims.

## Storage and access architecture

The Supabase development project stores fictional profiles and check-ins in PostgreSQL. RLS limits access by authenticated user; FastAPI verifies the user token and uses user-scoped access for reads. Research exports use a separate pseudonymous identifier. A production/pilot environment is not yet approved: confirm hosting region and data-transfer requirements, institutional approval, access logs, secure backups, retention, deletion, encryption and incident handling before collecting real health data. Use separate development and pilot environments. Never expose a service-role or secret key in Flutter, Git or shared logs.

## Dataset and deployment gates

Run two-account read/write isolation tests and unauthenticated API tests before treating the prototype as access-controlled. For real evaluation, define the comparison protocol, candidate exposure logging, missing feedback handling and participant-level split before recruitment. Free-tier hosting is for synthetic development/demo only until the research governance requirements are met.
