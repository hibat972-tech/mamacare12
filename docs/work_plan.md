# Work Plan — Supabase-adjusted delivery

Source: D7, 8 December 2026–8 January 2027. Original deadlines and research deliverables retained; technical tasks adapted to the chosen Flutter + Supabase + FastAPI architecture on 12 December. This revised allocation is proposed for team/supervisor agreement, not an approved change to the university deadline.

| Dates | Backend / data | App | Report |
|---|---|---|---|
| Dec 8–14 | Confirm private repository and team access; Supabase project and demo migration; verify Auth and protected summary read; document RLS and API ownership | Flutter setup, RTL skeleton, theme, demo and wireframes for login/profile/consent | Compare 3 apps; context-aware summary; architecture and dataset draft |
| Dec 15–21 | Test two-account RLS, token rejection and writes; finalize profile/consent contract; migrate agreed fields; update API tests | Supabase Auth login/register, session handling, errors, profile validation and consent | Introduction; architecture diagram; final dataset table |
| Dec 22–28 | Implement profile/check-in flow, consent and authorization; reconcile schema and catalog path; prepare server-side integration | Profile editing, onboarding, logout, session expiry and temporary home; synthetic check-in flow | Background; competitor table; refine introduction |
| Dec 29–Jan 4 | Document reproducible startup; synthetic demo deployment if feasible; API docs and fixes | RTL polish; second/third device testing; README and backup demo | Assemble and cross-review report |
| Jan 5–8 | Apply supervisor feedback | Apply feedback | Submit |

Docker is optional for local FastAPI reproducibility, not required to host Supabase PostgreSQL. The team must confirm any revised schedule. Ranking, screening integration and pilot work are scheduled separately with the supervisor; clinical evaluation is outside this delivery. See [progress](progress.md) for verified milestones.
