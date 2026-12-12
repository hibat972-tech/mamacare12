# Supabase Transition and Development Runbook

Development only: fictional data, no real participants. Existing backend and research files remain intact. The new demo entry point is separate from `app.main`.

## Setup

1. Open the existing `rafiqa-dev` Supabase project. For a fresh development project only, run `supabase/migrations/001_demo.sql` once in SQL Editor. Do not rerun an already applied migration.
2. Set `backend/.env` with `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY`; use placeholders in examples, never actual credentials in Git. Verify `git check-ignore backend/.env` and ensure it is not tracked (`git ls-files backend/.env` should return nothing).
3. In PowerShell from the project directory:

```powershell
cd backend
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m pip install python-dotenv
python -m uvicorn app.supabase_demo:app --reload
```

Open `http://127.0.0.1:8000/docs`. `/health` is a liveness test only. Create a confirmed fictional account in Supabase Auth, sign in, and pass the user access token to `/demo/summary`; never print or share the token or password. The reported authenticated empty summary returned HTTP 200.

4. In a second terminal, from the repository root, enter `mobile`, check `flutter doctor` and `flutter devices`. If the project is not initialized, back it up before `flutter create .`. Install `supabase_flutter` and `http` using `flutter pub add supabase_flutter http` if needed. For Windows desktop with required tooling:

```powershell
flutter run -d windows -t lib/supabase_demo.dart `
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co `
  --dart-define=SUPABASE_KEY=YOUR_PUBLISHABLE_KEY `
  --dart-define=API_URL=http://127.0.0.1:8000
```

Use the actual existing entry point if the team has since moved the demo to `main.dart`. Chrome requires explicit restricted CORS configuration on FastAPI; Android emulator uses `10.0.2.2` for the host and a debug-only HTTP allowance if needed. Use HTTPS for deployed clients. These commands are based on the prepared prototype, not an audit of the latest local files.

## Acceptance tests

| Test | Expected outcome | Status |
|---|---|---|
| Backend startup / Swagger | HTTP 200 | Reported pass |
| Test login | HTTP 200 | Reported pass |
| Protected empty summary | 200, zero records, null averages | Reported pass |
| No token / invalid token | 401 | Pending |
| Save fictional check-in then read summary | Correct values | Pending confirmation |
| Second account reads or updates first account rows | Denied or zero rows; no modification | Pending |
| Out-of-range check-in | Rejected | Pending |
| Flutter login, save, read, logout | Correct behavior and error handling | Pending confirmation |

## Deployment and safety

Choose a suitable HTTPS host for FastAPI, configure environment variables privately, verify CORS if relevant, and test from a second device. Do not enable clinical features or real-data collection without approvals. Rotate any test password previously shared in chat; use unique credentials. Supabase documentation: https://supabase.com/docs/guides/getting-started/quickstarts/flutter ; https://supabase.com/docs/guides/database/postgres/row-level-security ; https://supabase.com/docs/guides/getting-started/api-keys .
