# Family care update — MamaCare

Development prototype, fictional data only. All newly added educational material is draft, pending pediatric/postpartum clinical review. This update is an overlay for **MamaCare_Experience_Update**; no changes to the existing recommender, community, or previous migrations.

## Apply
1. In the project root, check `git branch --show-current` and `git status`. Stay on your feature branch. Commit or otherwise safely back up your work before applying this ZIP. Stop if your current home_screen.dart has edits you need to preserve.
2. Expand the archive into the project root (not into mobile/). Example PowerShell:
   `Expand-Archive -LiteralPath "$HOME\Downloads\MamaCare_Family_Update.zip" -DestinationPath . -Force`
3. In Supabase rafiqa-dev SQL Editor, open **supabase/migrations/007_family_care.sql**, paste the entire file and run once. It requires 001, 003, 004, 005 and 006 already applied. This changes the shared dev database independently of Git branches; agree with teammates. No credentials are in the archive and there is no destructive migration to existing tables.
4. Start FastAPI and Flutter with the same commands and dart-defines used for Experience_Update. No new dependencies or model retraining required. Test with fictional accounts only.
5. In mobile/: `flutter analyze`, `flutter test test/family_logic_test.dart`, and run in Chrome. Browser PDF: click Create PDF report, then print in the opened tab and choose Save as PDF. Calendar: export a reminder from its menu and import the .ics into your calendar, confirming its alarm. Native fallback copies text; native file export/push notifications not included.
6. Review git diff, stage only intended changes, commit and push your feature branch after smoke testing.

## Features
- Home: responsive layout with a journey hero, quick check-in, a multi-column feature grid, baby hub, library/community/support.
- Journey: completed calendar months, maternal recovery information, age-specific milestone examples from CDC ages (2, 4, 6, 9, 12 months). No personal developmental screening.
- Baby: manual timestamps, feed method and measurable bottle amounts only, optional duration for direct nursing, optional formula profile name/type; last logged feed. Sleep starts/stops persist in DB with time elapsed refreshed while screen is open; previous intervals may be logged and overlapping intervals are merged and clipped to the last 24h. Wet/dirty counters (both counts in both). Weight measured with reference values at completed months for term-born children with known sex ages 1–12 months only; no classifying as healthy, normal, abnormal, underweight, or estimating intake. Recent event list is capped (latest up to 60 per type, up to 1000 records over the recent 14-day window). At unusually high event volumes, counts may be incomplete.
- Vaccination: routine reported Palestinian age reference; recorded actual dates only. **Never computes a vaccine date, automatically marks anything overdue, schedules visits, or determines catch-up dosing.** Ages are guide labels, not calendar appointments. Mother confirms with clinic; no appointments exist until she explicitly chooses date and time. Special groups, campaigns and travel schedules not covered. Confirm local program/product, particularly rotavirus, with clinic.
- Organizer: vaccine, clinician-directed medication, clinic and other personal reminders. The mother sets title/date/time; actual completion is logged with her confirmation. No dose or repetition or treatment calculated. In-app status based on entered timestamp only; generic calendar export contains no clinical notes or medication names. Optional calendar import can allow out-of-app reminders depending on calendar/settings; no web/background scheduled push. No reminders are created automatically.
- Journal: separate entry per date, private owner-only policies, edit/delete; no automatic community/report/ML access. Database administrators retain privileged access; not end-to-end encrypted.
- Report: choose summary, last 14 days' available daily check-ins, personal notes/questions. Generates escaped HTML locally and opens browser print dialog on user click. No automatic upload/share, no journal access. Real PDF saved by Chrome's Save as PDF. Native fallback is text copy.
- New tables: baby_profiles, baby_events, baby_reminders, baby_vaccine_records, private_journal. All authenticated access is restricted to owning dev-consented profile; not read by FastAPI/ML scripts. Delete cascade on profile deletion. Existing backend unchanged.

## Source and clinical review register
References consulted December 2026. Content is intentionally concise and paraphrased; sources remain in documentation, not on mother's main UI. Verify local implementation and content with a pediatric clinician and maternal-health professional before real pilot.
- Palestinian schedule: WHO Immunization Data Portal https://immunizationdata.who.int/ ; reported schedule listing (WHO export retrieved 21 October 2026), https://vaccinedatanavigator.org/disease-risk/countries/pse.html . BCG first week, HepB birth, IPV 1/2 months, penta 2/4/6, OPV 2/4/6/18 months and 6 years, PCV 2/4/12 months, rotavirus reported 2/4/6 months (confirm product/dose), MMR 12/18 months, DTP 18 months, DT 6 years, Td 15 years. Historical national manual is not used to override the more recent reference.
- WHO Child Growth Standards weight-for-age https://www.who.int/tools/child-growth-standards/standards/weight-for-age ; rounded monthly -2 SD/median/+2 SD values as tabulated in WHO Pocket Book appendix https://www.ncbi.nlm.nih.gov/sites/books/NBK154442/?report=printable . Monthly anchors not individual z-scores or clinical assessments.
- WHO guidelines on physical activity, sedentary behaviour and sleep for children under 5 years: https://www.who.int/publications/i/item/9789241550536 . References 0–3 months 14–17 h, 4–11 months 12–16 h, 1–2 years 11–14 h including naps; descriptive totals do not identify adequacy.
- CDC milestones https://www.cdc.gov/act-early/milestones/index.html . Ages 2,4,6,9,12 months; no invented month-three milestone cutoffs.
- CDC infant and toddler nutrition https://www.cdc.gov/infant-toddler-nutrition/ ; feeding cues, formula and direct nursing; no prescriptive formula choice.
- CDC safe sleep https://www.cdc.gov/sudden-infant-death/sleep-safely/index.html .
- NHS postnatal recovery https://www.nhs.uk/baby/support-and-services/your-body-after-the-birth/ ; WHO maternal health recommendations https://www.who.int/publications/i/item/9789240080591 (clinician-tailored exercise rather than prescribing routine pelvic-floor training).
- NHS fever in children https://www.nhs.uk/symptoms/fever-in-children/ ; urgent assessment for measured temperature >=38 C under 3 months. Emergency signs include respiratory difficulty, severe lethargy and significant feeding changes. Not complete triage; absence of an alert is not reassurance.

## Smoke tests (on Windows/Chrome)
- Use two fictional test accounts. Verify that each account's journal, baby rows and reminders are invisible to the other (including via authenticated direct Supabase requests; SQL Editor admin bypasses RLS). Verify no anonymous access.
- On existing registered demo profile open Home, English and Arabic, narrow and wide view. Verify journey month matches date. Use a fictional profile with September birth and December dates.
- Enter breast feed and bottle feed, observe elapsed time and bottle quantity; wet+dirty diaper increments both. Start sleep, navigate away/reopen, stop sleep. Record prior sleep crossing midnight. Weight latest measurement displays date; WHO age anchor is not classification.
- Vaccine age reference appears with no created reminders. Add an actual fictional dose date; refresh and check. Enter a date/time for a fictional appointment, edit, complete, undo and delete it. Calendar export is opt-in. Test a dummy medicine appointment without dose recommendations.
- Journal save, reopen, choose a previous day, delete, prevent accidental unsaved exit.
- Report with different section selections; print/save PDF, Arabic and English text correctly shaped by browser; test special characters in notes and confirm no script execution.
- Run backend's previous suite (unchanged); verify hybrid recommendations and previous community still behave the same.
