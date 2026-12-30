> Historical guide for an earlier iteration. For the current context-v2/content-v3 update, migration 005/006, feature schema and new model results, see [Experience update](EXPERIENCE_UPDATE.md).

# Recommendation content v2 — fictional demonstration

This incremental overlay follows the earlier MamaCare ML update on the
`feature/ml-recommender` branch. It preserves all 24 IDs, four categories, duration
estimates, existing tags, support flags, draft status and candidate rules. It adds
Arabic titles, direct content, content type, content revision and internal evidence
metadata. The educational cards now convey useful information without asking the
reader to search elsewhere. The practical cards offer concrete, optional actions.

The API serializes an explicit display contract: title, content, type, revision,
category and existing ranking fields. It does not serialize source URLs or source
names. Flutter displays the title and content with the existing card design, and uses
a reading/helpfulness label for informational cards and a tried/helpfulness label for
actions. Arabic content remains Arabic in both interface languages. No source footer
is displayed in the mother's app, as requested. No new dependency, database migration,
authentication change, or model feature schema change is required.

The existing `tried` boolean is intentionally reused: for informational cards it
means "read", and for actionable cards it means "tried". The revision is exposed
for inspection, but history/feedback currently link to the item ID, not a separate
content revision. Earlier feedback can therefore refer to older wording. These are
fictional development records only; **do not combine them as evidence about content
v2 or use them for real training**. Before a study, record immutable exposure-time
content version and feature snapshots and validate related access policies.

## Internal evidence register

All content remains **draft**, including the sourced translations/paraphrases.
Sources are recorded in `catalog/recommendations_seed.csv` and here for the team;
they are not rendered in Flutter. Checked 23 December 2026.

| Item | Source | Scope |
|---|---|---|
| 7 | [CDC — Providing Care for Babies to Sleep Safely](https://www.cdc.gov/sudden-infant-death/sleep-safely/) | Back sleeping, flat firm surface, fitted sheet, no loose soft bedding |
| 8 | [CDC — Urgent Maternal Warning Signs](https://www.cdc.gov/hearher/maternal-warning-signs/index.html) | Examples of urgent symptoms and immediate care; not an exhaustive list or an automated safety assessment |
| 20 | [CDC — Pregnant and Postpartum Women](https://www.cdc.gov/hearher/pregnant-postpartum/) | Share concerns and seek care for persistent/severe or concerning difficulty |
| 21 | [CDC — Signs Your Child Is Hungry or Full](https://www.cdc.gov/infant-toddler-nutrition/mealtime/signs-your-child-is-hungry-or-full.html) | Age-labelled hunger/fullness cues; discuss feeding/nutrition concerns with clinician |
| 22 | [NHS — Your body after the birth](https://www.nhs.uk/pregnancy/labour-and-birth/your-body/) | General recovery, follow clinical care instructions, raise concerning symptoms |
| 23 | [CDC — Pregnant and Postpartum Women](https://www.cdc.gov/hearher/pregnant-postpartum/) | Preparing a healthcare conversation and asking useful questions |
| 24 | [NHS — Soothing a crying baby](https://www.nhs.uk/baby/caring-for-a-newborn/soothing-a-crying-baby/) | Basic comfort checks, gentle soothing, never shake, seek advice for abnormal/unconsolable crying |

Other items are team-authored, low-burden supportive activity prompts, not claimed
medical interventions or evidence-backed treatments. No approval or clinical evidence
is asserted by empty source fields. Item 15 remains marked needs_review and excluded
by the hybrid demo filter.

The educational card about warning signs is general information, not a triage result.
A real release needs independently accessible approved urgent-care information,
an approved safety workflow, specialist review, ethics approval and tested data
protection; a "non-diagnostic" label is not permission to collect real health data.
Continue to test only with fictional accounts/data.

## Apply on Windows

Stop the backend and Flutter with Ctrl+C in their terminal windows. In a third
PowerShell terminal, from the repository root, confirm the intended branch and a
clean working tree. If a target file has uncommitted work, inspect and preserve that
work before extracting.

```powershell
git branch --show-current
git status
Expand-Archive -LiteralPath "$HOME\Downloads\MamaCare_Content_Update.zip" -DestinationPath . -Force
git status
```

The catalog integrity hash changes even though ranking features did not. Regenerate
the fictional data and train on the new catalog before starting the backend, or the
hybrid engine correctly falls back to filtered rules. Existing .env and Supabase
tables are unchanged; no SQL to run.

```powershell
.\backend\.venv\Scripts\python.exe ml/generate_synthetic.py
.\backend\.venv\Scripts\python.exe ml/train_ranker.py
cd backend
.\.venv\Scripts\python.exe -m pytest -q
cd ..
```

To run just the new catalog and existing hybrid tests, with the generated model:
```powershell
cd backend
.\.venv\Scripts\python.exe -m unittest tests.test_content_cards tests.test_hybrid -v
cd ..
```

Restart both applications using the previous commands and the same fictional-mode
environment settings. In the suggestions response verify a title, direct content,
recommendation_type, content_version=content-v2, and the hybrid engine version;
source_name and source_url must be absent. Verify a card on the Arabic UI, that
educational cards say "قرأتها", that practical cards still say "جرّبته", and that
feedback saves/reopens. Run Flutter analysis locally if desired:

```powershell
cd mobile
flutter analyze
cd ..
```

The same synthetic ranking protocol is preserved. Because the feature schema and
simulated label generator are unchanged, matching synthetic scores would not establish
that the new text is more helpful. The content needs specialist/user evaluation.

Before committing, verify `git diff --stat` and `git status`. Stage only the specified
catalog, API presentation code, Flutter card/labels, test and this documentation.
Do not commit backend/.env, generated CSVs/models or participant information.
