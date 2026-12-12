# Literature Review

This document is a narrative synthesis of the team's research on postpartum well-being support and context-aware recommendation. Source IDs are listed in the [source index](research_sources.md).

## 1. Problem and Maternal Needs

The project addresses postpartum emotional well-being, stress, mood and sleep. D1 establishes the need for carefully evaluated digital support. D2 links sleep disruption, social support, relaxation and physical recovery to candidate supportive activities.

Based on this evidence, Rafiqa collects sleep, mood, energy, stress, loneliness, support availability and restrictions as inputs for selecting support content. These inputs are not used to diagnose any condition.

Prevalence figures cited in D1 originate from the Powerly protocol. The project does not use them as independent epidemiological estimates.

## 2. Evidence-Based Support

The WHO 2022 postnatal care guideline (W1) is the primary clinical reference. D2 holds 10 example activities, each with an evidence level, target population, source IDs and caveats; 20 further rows are reserved.

The evidence behind the activities varies in strength:

- **Breathing exercises:** the supporting evidence comes from general adult populations.
- **Sleep-block duration:** this is an engineering parameter, not a clinically established dose.
- **Expressive writing:** published findings are mixed.

All 10 activities have the status *draft* and require specialist review of source population, directness of evidence, contraindications and Arabic wording. Screening and professional referral are handled separately from lifestyle-activity ranking.

## 3. Related Research

| Study | Approach (as summarized in D1) | Relevance to Rafiqa | Limitation |
|---|---|---|---|
| P3MH (P1) | Pilot trial with 130 participants; repeated EPDS surveys and personalized resources in primary care | Connects questionnaire context, resources and professional care | Registry record only; no published outcomes identified; not an ML ranker |
| Powerly (P2) | Protocol for 140 pregnant women; 28 days of app use versus usual care | Short daily interaction and study design | Protocol without efficacy results; prenatal population |
| Midwives (P3) | Next-day content click prediction from app logs in India and Ethiopia | User–item interaction data and evaluation method | Health workers, not mothers; clicks do not measure helpfulness |

## 4. Recommender Systems

D3 covers content-based, collaborative, knowledge-based, hybrid and learned recommendation. Collaborative filtering depends on accumulated interaction history, so knowledge-based rules are the appropriate starting point under cold-start conditions. D4 distinguishes three ways of using context: pre-filtering, post-filtering and contextual modeling. T1 provides an overview of recommender systems in healthcare.

Rafiqa combines rule-based eligibility filtering with context-based ranking over reviewed candidates. See the [recommender design](recommender_design.md).

## 5. Existing Applications

The team compared Nara, Postpartum Journey and What to Expect on 8 December 2026 (D6). Rafiqa differentiates itself through mother-centered Arabic support, concise check-ins, explained suggestions and a safety pathway. The comparison covers three applications and does not establish global novelty. See the [comparison](similar_apps.md).

## 6. Data and Research Gap

D5 defines the learning target as user–day–item helpfulness. Postpartum depression classification datasets do not provide this label unless they also contain recommendation-level feedback. No suitable real interaction dataset has been identified so far.

Synthetic evaluation validates the data pipeline and model comparison procedure. It does not provide evidence of clinical effectiveness.

**Research question:** under safety constraints, does context-aware ranking improve perceived usefulness compared with a rule-based baseline?

A small pilot can establish feasibility and perceived usefulness. Clinical efficacy requires a separately designed study.

## 7. Planned Literature Work

- Review primary evidence on postpartum stress, mood, sleep, fatigue and social support, and document the measurement choices.
- Read the full WHO guideline and verify the catalog source details and their applicability.
- Review the Arabic EPDS validation, licensing, administration and local referral procedures with a specialist.
- Verify the technical references and search for public interaction datasets with suitable licenses and targets.
- Define a pilot protocol with the supervisor and obtain ethics approval.
