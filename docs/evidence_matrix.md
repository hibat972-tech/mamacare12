# Evidence Matrix

The evidence matrix is the team's research register. It links each finding to the design decision it supports and records its verification status. It is not a machine-learning dataset. Source IDs refer to the [source index](research_sources.md).

**Status values:** *Verified* (original source reviewed) · *Pending* (original source review outstanding) · *Specialist review* (clinical review outstanding).

| ID | Finding and source | Design use | Status |
|---|---|---|---|
| E01 | D2 A04, S2/S16: sleep disruption; preliminary and indirect evidence | Sleep input and rest candidates | Pending; no fixed clinical threshold applied |
| E02 | D2 A06, S6/S7: social support literature | Support-availability input and social candidates | Pending; specialist review |
| E03 | D2 A01, S3: breathwork evidence from general adults | Relaxation candidate | Indirect evidence; duration not validated |
| E04 | D2 A07, S8/S9/S17: mixed expressive-writing results | Optional candidate, not a default | Specialist review |
| E05 | W1; D2 S1: WHO postnatal care guideline | Evidence basis and eligibility review | Publication verified; detailed extraction pending |
| E06 | D1/P1: personalized resources following repeated surveys | Repeated check-ins and safety pathway | Registry record only |
| E07 | D1/P2: short daily intervention protocol | Interaction design and pilot planning | Protocol; no efficacy results |
| E08 | D1/P3: content interaction prediction | User–item–context training structure | Different population and label |
| E09 | D4: pre-filtering, post-filtering and contextual modeling | Candidate filter plus context ranker | Design decision |
| E10 | D5 pp. 6–7: binary helpfulness target and mother-based split | Dataset contract | Feedback policy defined in the [data plan](data_plan.md) |
| E11 | D6 pp. 3–5: team app comparison | Arabic RTL, explained suggestions, concise profile | Observational; "not seen" does not mean absent |

**Maintenance rule.** Each new row records the page or section, population, study design, effect and limitations before its status changes to *Verified*. Clinical approval is tracked as a separate status.
