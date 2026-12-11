# Literature review — Rafiqa

Working synthesis of the team research, not a completed systematic review. See [source index](research_sources.md).

## 1. Problem and maternal needs

The project focuses on postpartum emotional well-being, stress, mood and sleep management. D1 describes a need for carefully evaluated digital support. D2 connects sleep disruption, social support, relaxation and physical recovery to candidate supportive activities. These findings justify investigating sleep, mood, energy, stress, loneliness, support availability and restrictions as inputs, not diagnosing illness using them. A focused review of postpartum needs and validated measurement instruments is still required. D1 reports prevalence estimates from the Powerly protocol; do not present these as independently verified prevalence statistics without checking the original epidemiological evidence and definitions.

## 2. Evidence-based support

WHO's 2022 guideline (W1) provides a starting point for postnatal care. D2 contains 10 example activities with evidence levels, population, source IDs and caveats; 20 further rows are reserved. Evidence varies: breathing evidence includes general adults; sleep-block duration is an engineering suggestion rather than a proven dose; expressive writing has mixed findings. No draft activity should be considered clinically approved. Source population, directness, contraindications and Arabic wording require review. Screening and professional referral are separate from lifestyle ranking.

## 3. Related research

| Study | Approach as described in D1 | Relevance | Limitation |
|---|---|---|---|
| P3MH (P1) | Pilot trial, 130 participants; repeated EPDS surveys and personalized resources within primary care | Links questionnaire context, resources and professional care | Registry record; no published outcomes located by team; not an ML ranker |
| Powerly (P2) | Protocol for 140 pregnant women, 28 days of app use vs usual care | Short daily interaction and study design | Protocol, not efficacy results; prenatal target differs |
| Midwives (P3) | Next-day content click prediction from app logs in India and Ethiopia | User-item interactions and evaluation | Health workers, not mothers; clicks are not helpfulness |

## 4. Recommender systems

D3 reviews content-based, collaborative, knowledge-based, hybrid and learned recommendation. Collaborative filtering requires sufficient interaction history, whereas knowledge-based rules provide a starting point for cold start. D4 distinguishes context pre-filtering, post-filtering and contextual modeling. Rafiqa's proposed architecture combines rules with context-based ranking over reviewed candidates. T1 provides a healthcare recommender literature overview. See [technical design](recommender_design.md).

## 5. Existing applications

Team observations on 8 December 2026 compare Nara, Postpartum Journey and What to Expect (D6). The proposed differentiation is mother-centered Arabic support, concise check-ins, explained suggestions and a safety pathway. This is a scoped comparison, not proof of global novelty. See [comparison](similar_apps.md).

## 6. Data and research gap

D5 defines a user-day-item helpfulness target. A postpartum depression classification dataset would not supply this label unless it also contains recommendation-level feedback. No suitable real interaction dataset has been confirmed. Synthetic evaluation can validate the pipeline, not clinical effectiveness. The open research question is whether context-aware ranking improves perceived usefulness over the rule baseline under safety constraints. A small pilot can establish feasibility, not clinical efficacy.

## 7. Remaining literature tasks

- Review primary evidence on postpartum stress, mood, sleep, fatigue and social support; document measurement choices.
- Read the full WHO guideline and verify catalog source details and applicability.
- Review Arabic EPDS validation, licensing, administration and local referral procedures with a specialist.
- Verify technical references and search for public interaction datasets with suitable licenses and targets.
- Define a realistic pilot protocol with supervisor and ethics approval.
