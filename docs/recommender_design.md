# Recommender System Design

Sources: D3 (sections 3–8), D4 and D5. Rafiqa proposes a hybrid, context-aware recommender with a safety gate that precedes ranking.

## Architecture

```mermaid
flowchart TD
    A[Profile and recent check-ins] --> B[Context analysis]
    B --> C[Safety gate]
    C -->|Safety path required| S[Approved professional support pathway]
    C -->|Ordinary ranking allowed| F[Filter approved eligible candidates]
    K[Reviewed catalog] --> F
    F --> R[Rule baseline or ML ranker]
    R --> X[Up to 3 suggestions with reasons]
    X --> H[Exposure and optional feedback]
    H --> T[Offline training and evaluation]
```

## Design Principles

1. **Context handling.** D4 describes three paradigms: pre-filtering, post-filtering and direct contextual modeling. Rafiqa applies eligibility and needs pre-filtering, followed by context-aware scoring.
2. **Safety first.** Ordinary ranking never overrides the safety gate.
3. **Cold start.** The system starts with rules. Logistic Regression and Gradient Boosting are later compared on user–item–context features. Deep learning is not required.
4. **Baseline retention.** The rule baseline stays in production unless a trained ranker shows a clear improvement.
5. **Explanations.** Every suggestion stores the engine version and a verified reason. Reasons come from the rule or feature that triggered the suggestion, not from generated medical claims.
6. **Missing information.** Missing inputs or missing eligibility information are never treated as clearance.
7. **No safe candidate.** When no approved and eligible item exists, the system returns an empty list or an approved fallback. It does not generate advice.

## Initial Results (Synthetic Data)

Results reported in D3 on synthetic data:

| Model | Precision@3 | NDCG@3 |
|---|---:|---:|
| Rules | 0.398 | 0.460 |
| Logistic Regression | 0.389 | 0.429 |
| Gradient Boosting | 0.459 | 0.531 |

These figures are reported by D3 as initial simulated pipeline results; they have not been reproduced in this documentation update. Gradient Boosting scores highest, Logistic Regression scores below the rule baseline, and none of the figures represent real-user performance.

## Catalog Integration

The D2 workbook contains the Catalog, Sources and Legend sheets, with 10 populated activities and 20 reserved rows.

- The original A-series IDs and S-series references stay in the research workbook.
- After team review, each activity is mapped to a D5 integer `recommendation_id` and to one of the four runtime categories.
- The workbook's richer attributes (activity category, duration, best time of day) need a representation in the runtime schema.
- Draft rows are not converted automatically into a production-approved CSV; only rows with `approved` status enter production.
- `catalog/recommendations_seed.csv` is the runtime seed. `catalog/sources.csv` stores verified reference IDs if adopted.

## Integration with the adopted architecture

Flutter sends a Supabase user access token to FastAPI. FastAPI verifies the session, loads only authorized profile and check-in data, then runs the planned safety and recommendation services. Supabase stores authorized exposure and feedback records. The trained ranker is loaded server-side, not shipped with Flutter. Offline training uses protected pseudonymous exports; no live automatic retraining is planned. Only reviewed catalog content is eligible. The current `app.supabase_demo` provides a summary read only; this recommender workflow and approved screening are not yet integrated into it. See [architecture](architecture.md).
