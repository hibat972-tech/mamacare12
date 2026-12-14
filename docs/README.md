# Rafiqa — Project Documentation

Rafiqa is a mother-centered Arabic well-being application for the postpartum period. It offers short daily check-ins, explained support suggestions and a safety pathway. It is a support tool; it does not diagnose or treat any condition.

**Last updated:** 12 December 2026  
**Status:** Documentation release for supervisor review; implementation and clinical approval remain in progress

## Contents

| Document | Purpose |
|---|---|
| [Architecture](architecture.md) | Adopted Flutter, Supabase and FastAPI architecture and trust boundaries |
| [Supabase transition](supabase_transition.md) | Development setup and acceptance tests |
| [Release notes](release_notes.md) | Changes and submission limitations |
| [Literature review](literature_review.md) | Clinical background, related systems, recommender methods and research gap |
| [Evidence matrix](evidence_matrix.md) | Research findings mapped to design decisions |
| [Input/output specification](input_output_spec.md) | Functional contract between the Flutter app and the backend |
| [Data dictionary](data_dictionary.md) | Field names, types, validation rules and missing-value handling |
| [Data plan](data_plan.md) | Data collection, protection, machine learning and evaluation |
| [Survey questions](survey_questions.md) | Arabic needs-assessment questionnaire (not an EPDS) |
| [Recommender design](recommender_design.md) | Ranking and safety architecture |
| [Related applications](similar_apps.md) | Competitor observations and scope decisions |
| [Work plan](work_plan.md) | Schedule for 8 December 2026 – 8 January 2027 |
| [Progress](progress.md) | Completed milestones and open tasks |
| [Source index](research_sources.md) | Drive files and external references |
| [Database design](database_design.md) | Logical data model and schema review checklist |

## Conventions

- **Source IDs.** `D1`–`D9` denote team Drive files, `W1`, `T1`, `P1`–`P3` and `C1`–`C3` denote external references, and `S1`–`S17` denote catalog references. All are listed in the [source index](research_sources.md).
- **Data handling.** The Drive holds the original research files and the activity workbook. Raw participant data, consent records, credentials and private report drafts are kept outside Git.
- **Clinical content.** Activity content, screening workflow and safety protocols require specialist approval before any real-world use.
- **Scope.** These documents define the design and its research basis. The source code and database are tracked separately in [Progress](progress.md).

## Adopted technology stack

Flutter (Dart) is the client; Supabase provides managed authentication and PostgreSQL with Row Level Security (RLS); FastAPI provides server-side analysis, safety and recommendation logic. Scikit-learn supports offline model training. The cloud database and authenticated local API read are demonstrated; deployment of FastAPI, complete Flutter integration and clinical workflows remain open. See [architecture](architecture.md).
