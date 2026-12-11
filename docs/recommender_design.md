# Recommender system design

Sources D3 (especially sections 3–8), D4 and D5. Proposed hybrid context-aware system.

## Architecture

```mermaid
flowchart TD
 A[Profile and recent check-ins] --> B[Context analysis]
 B --> C[Safety gate]
 C -->|Safety path required| S[Approved professional support pathway]
 C -->|Ordinary ranking allowed| F[Filter approved eligible candidates]
 K[Reviewed catalog] --> F
 F --> R[Rule baseline or ML ranker]
 R --> X[Top 2 or 3 with reasons]
 X --> H[Exposure and optional feedback]
 H --> T[Offline training and evaluation]
```

D4 identifies three context methods: pre-filtering, post-filtering and direct contextual modeling. Use eligibility and needs pre-filtering plus context-aware scoring; ordinary ranking must never override safety. Start with rules for cold start. Later compare Logistic Regression and Gradient Boosting on user-item-context features. No deep learning requirement.

D3 reports the following **synthetic** results (not reproduced in this update):

| Model | Precision@3 | NDCG@3 |
|---|---:|---:|
| Rules | 0.398 | 0.460 |
| Logistic Regression | 0.389 | 0.429 |
| Gradient Boosting | 0.459 | 0.531 |

These figures demonstrate an initial simulated pipeline only. Retain baseline if a trained ranker does not add value. Store engine version and explanations; prefer verified reasons over generated medical claims. Missing inputs or eligibility information should not be interpreted as clearance. No approved safe candidate means an empty list or approved fallback, not invented advice.

## Catalog integration

D2 workbook contains Catalog, Sources, Legend; 10 populated activities and 20 reserved rows. Preserve original A-series IDs and S-series references in the research workbook. Map to D5 integer recommendation IDs and four runtime categories only after team review. Activity categories, duration and best time in the workbook are richer than D5; decide how to represent them. Do not convert draft rows into production-approved CSV automatically. `catalog/recommendations_seed.csv` is the runtime seed; `catalog/sources.csv` can store verified reference IDs if adopted.
