> Current experience update: see [install and test](../docs/EXPERIENCE_UPDATE.md) for bilingual content, new 005/006 migrations, daily context, library and moderated community.

# Mobile app (Flutter)

Arabic (right-to-left) and English. The user chooses the language on the first screen.

## Run in Chrome

Start the backend first (see the root README), then:

```bash
cd mobile
flutter pub get
flutter run -d chrome --web-port 5000 \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_KEY=YOUR_PUBLISHABLE_KEY \
  --dart-define=API_URL=http://127.0.0.1:8000
```

Use the publishable key only. Never put a secret key in the app. Flutter 3.50 or newer is required (`pubspec.yaml`).

## Structure of `lib/`

```
lib/
├── main.dart            starts Supabase from --dart-define values
├── app.dart             theme, language screen, authentication gate
├── core/                config, translations (strings.dart), profile options, illustrations, shared widgets
└── features/
    ├── auth/            sign-in, registration, welcome-back choice
    ├── onboarding/      mother profile form and service
    ├── home/            home screen
    ├── checkin/         daily check-in
    ├── suggestions/     today's suggestions (calls FastAPI /recommendations/today)
    └── progress/        seven-day charts
```

`lib/supabase_demo.dart` is the earlier integration demo; run it with `flutter run -t lib/supabase_demo.dart ...`.

## Notes

- The profile answer options in `core/profile_options.dart` are provisional until the team and the supervisor approve them.
- Suggestion texts come from the catalog (currently Arabic and draft) and are shown with a notice that they are experimental and not medical advice.
- Each suggestion has star feedback and an "I tried it" switch (needs `supabase/migrations/004_recommendation_feedback.sql`; without it the controls are hidden).
- Not implemented yet: EPDS screening and the safety screen.
- Development uses fictional data only.
