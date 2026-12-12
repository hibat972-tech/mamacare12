# Rafiqa (رفيقة)

**AI-Powered Postpartum Well-being and Personalized Support**

Graduation Project — Computer Engineering  
Birzeit University | Academic Year 2026/2027

## 1. Project Overview

Rafiqa is a supportive mobile application designed to help mothers during the first months after childbirth.

The application aims to monitor maternal well-being through daily check-ins, identify personal well-being trends, and provide 2–3 personalized, context-aware, and explainable recommendations based on the mother's individual needs and circumstances.

A separate safety pathway handles postpartum mental health screening using the Edinburgh Postnatal Depression Scale (EPDS) and guides mothers toward professional support when appropriate.

> Rafiqa is a supportive tool, not a medical diagnostic or treatment system. Artificial intelligence does not diagnose a mother's mental health condition or replace healthcare professionals.

## 2. Project Objectives

- Support mothers during the postpartum period.
- Monitor emotional and physical well-being through daily check-ins.
- Analyze patterns in mood, energy, sleep, stress, and other relevant indicators.
- Provide personalized, evidence-informed recommendations.
- Develop and evaluate a hybrid context-aware recommendation system.
- Ensure user privacy, data security, explainability, and safety.
- Evaluate machine learning ranking approaches against a rule-based baseline.

## 3. Core Features

| Feature | Description |
|---|---|
| Authentication | Secure registration and login using Supabase Auth. |
| Mother Profile | Personal information and postpartum context. |
| Daily Check-ins | Recording daily well-being indicators. |
| Well-being Dashboard | Visualization of personal trends and historical records. |
| Personalized Recommendations | Context-aware ranking of suitable activities and suggestions. |
| Recommendation Feedback | Collecting user feedback to evaluate recommendation usefulness. |
| EPDS Screening | A separate mental health screening and safety pathway. |
| Explainable AI | Providing understandable reasons behind recommendations. |
| Privacy and Security | Authentication, access control, and user-specific data protection. |

The community feature is outside the current project scope to prioritize the personalized support and AI components.

## 4. System Architecture

Rafiqa follows a modular architecture that separates the mobile application, cloud data services, backend business logic, and machine learning components.

```mermaid
flowchart TD
    A[Flutter Mobile Application]
    B[Supabase Authentication]
    C[Supabase PostgreSQL Database]
    D[FastAPI Backend]
    E[Well-being Analysis]
    F[Safety and Screening Rules]
    G[Recommendation Engine]
    H[Machine Learning Ranker]
    I[Recommendation Catalog]

    A --> B
    A <-->|RLS-protected Data API| C
    A <-->|Authenticated Requests| D
    D -->|Token Verification| B
    D <-->|User-scoped Data Access| C
    D --> E
    D --> F
    D --> G
    G --> I
    G --> H
```

### Flutter — Mobile Application

Responsible for:

- User interface and interaction.
- Authentication screens.
- Mother profile management.
- Daily check-in forms.
- Well-being dashboards.
- Displaying recommendations and explanations.
- Collecting recommendation feedback.

### Supabase — Cloud Data and Authentication

Responsible for:

- User registration and authentication.
- Managed PostgreSQL database.
- User session management and access tokens.
- Database access through the Supabase Data API.
- Row Level Security (RLS).
- User-specific data storage and retrieval.

### FastAPI — Backend and Intelligence Layer

Responsible for:

- Supabase access token verification.
- Business logic and data validation.
- Well-being data analysis.
- Safety rules and screening logic.
- Recommendation generation and ranking.
- Machine learning model integration.
- Recommendation explanations.

### Machine Learning

Responsible for learning and evaluating personalized recommendation ranking based on contextual features and recommendation feedback.

Machine learning does not override safety rules or make medical diagnoses.

## 5. Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter / Dart |
| Backend | Python / FastAPI |
| Database | PostgreSQL |
| Cloud Data Platform | Supabase |
| Authentication | Supabase Auth |
| Database Security | Row Level Security (RLS) |
| Machine Learning | Scikit-learn |
| Data Processing | Pandas / NumPy |
| API Communication | REST API / HTTP / JSON |
| Backend Testing | Pytest |
| Version Control | Git / GitHub |
| Development Environment | Visual Studio Code |
| Documentation | Markdown / Mermaid |
| Local Development (Optional) | Docker |

## 6. Recommendation System

Rafiqa adopts a proposed **Hybrid Context-Aware Recommendation System** that combines:

1. Evidence-informed recommendation catalog.
2. Contextual information about the mother.
3. Daily well-being indicators and historical patterns.
4. Rule-based filtering and safety constraints.
5. Machine learning-based recommendation ranking.
6. User feedback and recommendation explanations.

### Recommendation Pipeline

```mermaid
flowchart TD
    A[Mother Profile and Daily Check-ins]
    B[Context and Trend Analysis]
    C[Safety Assessment]
    D{Safety Concern?}
    E[Professional Support Guidance]
    F[Filter Eligible Recommendations]
    G[Rule-Based or ML Ranking]
    H[Select Top 2-3 Recommendations]
    I[Generate Explanations]
    J[Collect User Feedback]

    A --> B
    B --> C
    C --> D
    D -->|Yes| E
    D -->|No| F
    F --> G
    G --> H
    H --> I
    I --> J
```

### Research Question

Under safety constraints, does context-aware ranking improve perceived usefulness compared with a rule-based baseline?

Synthetic data is used for development and preliminary pipeline evaluation. Results obtained from synthetic data must not be presented as clinical evidence or proof of effectiveness for real mothers.

## 7. Repository Structure

```text
rafiqa/
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── supabase_demo.py
│   │   ├── services/
│   │   │   ├── analysis.py
│   │   │   ├── rules.py
│   │   │   └── safety.py
│   │   └── routers/
│   ├── tests/
│   ├── .env.supabase.example
│   └── requirements.txt
│
├── mobile/
│   ├── android/
│   ├── ios/
│   ├── web/
│   ├── lib/
│   │   ├── main.dart
│   │   └── supabase_demo.dart
│   ├── test/
│   ├── pubspec.yaml
│   └── pubspec.lock
│
├── supabase/
│   └── migrations/
│       └── 001_demo.sql
│
├── ml/
│   ├── generate_synthetic.py
│   ├── train_ranker.py
│   ├── data/
│   └── models/
│
├── catalog/
├── db/
│   └── schema.sql
│
├── docs/
│   ├── README.md
│   ├── architecture.md
│   ├── data_dictionary.md
│   ├── data_plan.md
│   ├── database_design.md
│   ├── evidence_matrix.md
│   ├── input_output_spec.md
│   ├── literature_review.md
│   ├── progress.md
│   ├── recommender_design.md
│   ├── release_notes.md
│   ├── research_sources.md
│   ├── similar_apps.md
│   ├── supabase_transition.md
│   ├── survey_questions.md
│   └── work_plan.md
│
├── docker-compose.yml
├── .gitignore
└── README.md
```

The Supabase migration directory contains the initial cloud database implementation. The original `db/schema.sql` and Docker configuration are retained as draft or optional local-development resources and are not the authoritative deployed database schema.

Local datasets, trained models, virtual environments, and secret configuration files must not be committed.

## 8. Getting Started

### Prerequisites

- Git
- Python
- Flutter SDK
- Visual Studio Code
- Supabase account and project

### Clone the Repository

```bash
git clone https://github.com/Aya-Hamayel/rafiqa.git
cd rafiqa
```

### Backend Setup

Navigate to the backend directory:

```bash
cd backend
python -m venv .venv
```

Activate the virtual environment on Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

On Linux or macOS:

```bash
source .venv/bin/activate
```

Install the required dependencies:

```bash
pip install -r requirements.txt
pip install httpx python-dotenv
```

Run the existing backend tests:

```bash
python -m pytest
```

### Supabase Configuration

Create or obtain access to the team's Supabase development project.

Create a local `backend/.env` file using `backend/.env.supabase.example` as a template.

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

Never commit the actual `.env` file or include privileged Supabase keys in client-side code.

Apply the initial database migration using the Supabase SQL Editor:

```text
supabase/migrations/001_demo.sql
```

The initial integration includes:

- Supabase-managed user accounts.
- `mother_profiles` table.
- `daily_checkins` table.
- Initial Row Level Security policies.

The complete production database schema remains under development.

### Run the Existing Backend

```bash
uvicorn app.main:app --reload
```

### Run the Supabase Integration Demo

Stop the previous server before starting the integration demo on the same port.

```bash
python -m uvicorn app.supabase_demo:app --reload
```

API documentation:

```text
http://127.0.0.1:8000/docs
```

Available integration demo endpoints:

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Backend health check. |
| GET | `/demo/summary` | Authenticated well-being summary. |

The summary endpoint requires a valid Supabase access token.

The existing backend and Supabase integration demo are currently separate entry points and will be consolidated during development.

### Flutter Setup

From the repository root:

```bash
cd mobile
flutter doctor
flutter pub get
```

Configure the required Supabase project URL, publishable key, and backend URL according to the mobile integration configuration.

Run the application using Chrome for local development:

```bash
flutter run -d chrome --web-port 3000
```

The FastAPI integration demo currently permits the local Flutter web origin:

```text
http://localhost:3000
```

For physical mobile devices, configure a reachable backend address instead of localhost.

### Machine Learning Pipeline

From the repository root:

```bash
cd ml
pip install -r requirements.txt
python generate_synthetic.py
python train_ranker.py
```

The synthetic data pipeline is intended for development, model comparison, and preliminary technical evaluation only.

## 9. Database and Security

Rafiqa uses Supabase PostgreSQL as its primary cloud database.

The proposed security architecture includes:

- Supabase-managed authentication.
- UUID-based user identifiers.
- Row Level Security on user-specific tables.
- Access token verification in FastAPI.
- Restricted access to personal well-being records.
- Separation of application data from research datasets.
- Secure handling of sensitive maternal health information.
- No privileged database keys in mobile application code.

Full cross-user isolation, authorization, and security testing are required before using real participant data.

## 10. Project Documentation

Detailed research and technical documentation is available in the [docs directory](docs/README.md).

| Document | Purpose |
|---|---|
| [Architecture](docs/architecture.md) | System architecture and technology responsibilities. |
| [Literature Review](docs/literature_review.md) | Scientific background and related work. |
| [Evidence Matrix](docs/evidence_matrix.md) | Research evidence and project design decisions. |
| [Research Sources](docs/research_sources.md) | Research references and source tracking. |
| [Similar Applications](docs/similar_apps.md) | Competitor and feature analysis. |
| [Input/Output Specification](docs/input_output_spec.md) | System inputs, outputs, and proposed data contracts. |
| [Data Dictionary](docs/data_dictionary.md) | Data fields, types, constraints, and definitions. |
| [Data Plan](docs/data_plan.md) | Data collection, privacy, and evaluation strategy. |
| [Database Design](docs/database_design.md) | Proposed database schema and relationships. |
| [Recommender Design](docs/recommender_design.md) | Recommendation algorithms and evaluation strategy. |
| [Survey Questions](docs/survey_questions.md) | Draft user-needs questionnaire. |
| [Supabase Transition](docs/supabase_transition.md) | Cloud database and authentication integration. |
| [Work Plan](docs/work_plan.md) | Project milestones and development schedule. |
| [Progress](docs/progress.md) | Completed and pending tasks. |
| [Release Notes](docs/release_notes.md) | Documentation updates and architectural decisions. |

## 11. Current Project Status

**Development stage: Research, Infrastructure, and Initial Integration**

Last updated: December 12, 2026.

### Completed

- [x] Initial project structure.
- [x] GitHub repository and branching workflow.
- [x] Initial literature review and research organization.
- [x] Research and technical documentation structure.
- [x] Initial input/output specification.
- [x] Initial data dictionary.
- [x] Proposed recommendation system architecture.
- [x] Initial FastAPI backend and tests.
- [x] Supabase cloud project setup.
- [x] Initial PostgreSQL tables.
- [x] Initial RLS configuration.
- [x] Supabase Authentication integration test.
- [x] Successful authenticated FastAPI database read.
- [x] Flutter project initialization.
- [x] Flutter integration demo implementation.
- [x] Documentation update for Supabase architecture.

### In Progress

- [ ] Complete Flutter end-to-end integration testing.
- [ ] Finalize data contracts and database design.
- [ ] Integrate the existing backend with Supabase.
- [ ] Test authenticated database writes.
- [ ] Verify cross-user data isolation.
- [ ] Review the recommendation catalog and research evidence.
- [ ] Develop the daily check-in interface.
- [ ] Develop the well-being dashboard.

### Planned

- [ ] Specialist review of recommendations and safety thresholds.
- [ ] EPDS screening integration and safety validation.
- [ ] Complete hybrid recommendation engine.
- [ ] Machine learning ranking and evaluation.
- [ ] Recommendation feedback collection.
- [ ] Ethical approval and consent procedures.
- [ ] Real participant evaluation, subject to approval.
- [ ] System deployment.
- [ ] Final testing and graduation project report.

## 12. Research Ethics and Safety

Rafiqa handles sensitive postpartum well-being information. Therefore:

- Real participant data must never be committed to GitHub.
- Data collection must follow applicable ethical approval and informed consent procedures.
- Synthetic data must be clearly distinguished from real participant data.
- Recommendation content and clinical safety thresholds require specialist review.
- EPDS is a screening tool, not a diagnostic tool.
- Safety rules must take priority over machine learning recommendations.
- High-risk situations must be directed toward appropriate professional support.
- AI-generated outputs must not provide medical diagnoses or replace healthcare professionals.
- Research datasets must be de-identified or pseudonymized as appropriate.

## 13. Team Development Guidelines

### Branching Strategy

| Branch | Purpose |
|---|---|
| `main` | Stable and reviewed project version. |
| `dev` | Integration of ongoing development. |
| `feature/<name>` | Individual feature development. |
| `fix/<name>` | Bug fixes. |
| `docs/<name>` | Documentation and research updates. |

Recommended workflow:

```bash
git switch dev
git pull --ff-only origin dev
git switch -c feature/feature-name
```

After completing and testing the changes:

```bash
git add <changed-files>
git commit -m "Describe the completed changes"
git push -u origin feature/feature-name
```

Open a pull request into `dev` for review by the other team member.

Merge reviewed and tested changes into `main`.

### Repository Rules

- Keep the repository private.
- Never commit `.env` files, passwords, access tokens, or privileged API keys.
- Never commit real participant data.
- Do not force-push shared branches.
- Use meaningful commit messages.
- Review changes before merging.
- Keep documentation consistent with implementation.
- Clearly distinguish implemented features from proposed features.
- Update project progress after completing major milestones.

## 14. Academic Disclaimer

Rafiqa is an academic graduation project developed for research and educational purposes at Birzeit University.

The application is not a certified medical device and is not intended to diagnose, treat, cure, or prevent medical or mental health conditions.

All medical recommendations, screening thresholds, and safety procedures require appropriate professional review before real-world use.

---

**Rafiqa (رفيقة) — Personalized support for the postpartum journey.**

Birzeit University — Computer Engineering Department  
Graduation Project | 2026/2027
