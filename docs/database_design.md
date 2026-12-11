# Database design review

D8 is the team's original ER image; D5 describes the draft data contract. The current `db/schema.sql` was not supplied in this Drive export, so this document does not claim exact implemented table names or relationships.

## Proposed review model

```mermaid
erDiagram
 USER ||--o| MOTHER_PROFILE : has
 MOTHER_PROFILE ||--o{ DAILY_CHECKIN : records
 MOTHER_PROFILE ||--o{ SCREENING : completes
 MOTHER_PROFILE ||--o{ RECOMMENDATION_HISTORY : receives
 RECOMMENDATION ||--o{ RECOMMENDATION_HISTORY : appears_in
 RECOMMENDATION_HISTORY ||--o| RECOMMENDATION_FEEDBACK : receives
 MOTHER_PROFILE ||--o{ SAFETY_EVENT : triggers
```

This diagram is a proposed logical mapping, not a transcription of D8. Verify it with the team before replacing the original diagram.

## Review checklist

- Unique email and one check-in per mother per date; enforce allowed ranges and foreign keys.
- Keep password hash and consent version/time; authorize access by authenticated identity.
- Link feedback to individual exposure, not merely item ID; store engine version and rank.
- Preserve catalog source IDs, review state and eligibility; decide how to map workbook categories/IDs.
- Define sensitive-field access/encryption, retention, deletion and backups.
- Decide optional values, time zone, EPDS scoring ownership and missing observations.
- Align PostgreSQL schema, Pydantic models, Flutter contract and ML export; test migrations.
