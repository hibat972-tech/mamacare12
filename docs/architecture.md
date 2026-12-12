# System Architecture

**Decision date:** 12 December 2026. **Status:** adopted development direction; target implementation incomplete.

Rafiqa is an Arabic postpartum well-being support application. It is not a diagnostic or treatment system. To reduce infrastructure work and preserve the engineering focus on safe, personalized recommendation, the team uses Flutter, Supabase and FastAPI instead of implementing authentication and hosting PostgreSQL independently.

```mermaid
flowchart TD
    U[Flutter app] -->|Register / login| A[Supabase Auth]
    A -->|User access token| U
    U -->|Own profile and check-ins with token| D[Supabase Data API and PostgreSQL / RLS]
    U -->|HTTPS and bearer token| F[FastAPI]
    F -->|Verify token| A
    F -->|User-scoped data access| D
    F --> R[Analysis and safety gate]
    R --> M[Reviewed catalog and rule / ML ranking]
    M --> F
    F -->|Summary or approved suggestions| U
    D -.->|Protected pseudonymous export| T[Offline scikit-learn training]
    T -.->|Validated model artifact| M
```

| Component | Responsibility | Current status |
|---|---|---|
| Flutter | Arabic RTL, onboarding, profile, daily check-in and feedback | Demo setup; final interface not confirmed |
| Supabase Auth | Credentials, email login and user sessions | Test login HTTP 200 |
| Supabase PostgreSQL | Managed database and RLS | Two demo tables; initial read tested |
| FastAPI | Verify identity, analyze data, enforce safety, rank reviewed recommendations | Local summary demo tested; clinical workflow not integrated |
| scikit-learn | Offline model training and evaluation | Synthetic results reported in D3 |
| GitHub | Version control, docs and migrations | `main` and `dev`; confirm private access |
| Cloud API hosting | HTTPS endpoint for remote clients | Planned; Render is a candidate, not a completed deployment |

## Trust boundaries

The Flutter publishable key identifies the project, not the user; the user token supplies identity. Never embed a secret/service-role key. FastAPI validates tokens and derives ownership from the authenticated user. RLS enforces database access independently of UI. Catalog review, safety logic and exposure creation are server-controlled. Use minimal logs without health data or tokens. Development uses fictional data only. Any real pilot requires approved hosting, ethics, consent, clinical safety and security review.

## Request lifecycle

1. User signs in through Supabase Auth.
2. Flutter accesses authorized profile/check-ins or sends a bearer token to FastAPI.
3. FastAPI verifies the token and retrieves authorized context; the demo currently returns only summary averages.
4. Target system evaluates the safety gate before ranking reviewed eligible candidates; returns explanations, records exposure and later receives feedback.
5. Offline training uses protected research exports and evaluation; deployment of a new ranker requires review.

## Decision rationale and trade-offs

Managed auth/database reduce implementation time; SQL migrations and Python services remain under team control. RLS and token verification require explicit testing, and cloud availability and data location must be considered. No dedicated ML server is required for the proposed lightweight ranker. Final hosting and pilot readiness are independent decisions.
