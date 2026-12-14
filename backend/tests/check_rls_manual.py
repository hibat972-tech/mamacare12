"""MANUAL check of Row Level Security against the real development project (not run by pytest).

Needs two confirmed fictional test accounts. Set these environment variables, then run:
    python tests/check_rls_manual.py
SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, A_EMAIL, A_PASSWORD, B_EMAIL, B_PASSWORD
Never print or share tokens or passwords. Use fictional data only.
"""
import os
import sys

import httpx

URL = os.environ["SUPABASE_URL"].rstrip("/")
KEY = os.environ["SUPABASE_PUBLISHABLE_KEY"]
results = []


def check(name, ok):
    results.append(ok)
    print(("PASS  " if ok else "FAIL  ") + name)


def sign_in(email, password):
    r = httpx.post(f"{URL}/auth/v1/token", params={"grant_type": "password"}, headers={"apikey": KEY},
                   json={"email": email, "password": password}, timeout=15)
    r.raise_for_status()
    body = r.json()
    return body["user"]["id"], {"apikey": KEY, "Authorization": f"Bearer {body['access_token']}", "Content-Type": "application/json"}


uid_a, ha = sign_in(os.environ["A_EMAIL"], os.environ["A_PASSWORD"])
uid_b, hb = sign_in(os.environ["B_EMAIL"], os.environ["B_PASSWORD"])
rest = f"{URL}/rest/v1"
day = "2026-01-20"

# A creates a profile and a check-in (upsert, so the script can be re-run)
up = {**ha, "Prefer": "resolution=merge-duplicates"}
httpx.post(f"{rest}/mother_profiles", headers=up, json={"mother_id": uid_a, "delivery_date": "2026-01-01"}, timeout=15)
r = httpx.post(f"{rest}/daily_checkins", headers=up, json={"mother_id": uid_a, "checkin_date": day, "mood": 3, "energy": 2, "sleep_hours": 5}, timeout=15)
check("A can save her own check-in", r.status_code in (200, 201, 204))

r = httpx.get(f"{rest}/daily_checkins", headers=ha, params={"mother_id": f"eq.{uid_a}"}, timeout=15)
check("A can read her own check-in", r.status_code == 200 and len(r.json()) >= 1)

r = httpx.get(f"{rest}/daily_checkins", headers=hb, params={"mother_id": f"eq.{uid_a}"}, timeout=15)
check("B reads zero of A's check-ins", r.status_code == 200 and r.json() == [])

r = httpx.patch(f"{rest}/daily_checkins", headers={**hb, "Prefer": "return=representation"}, params={"mother_id": f"eq.{uid_a}"}, json={"mood": 1}, timeout=15)
check("B cannot modify A's check-in", (r.status_code == 200 and r.json() == []) or r.status_code in (204, 401, 403))

r = httpx.post(f"{rest}/daily_checkins", headers=hb, json={"mother_id": uid_a, "checkin_date": "2026-01-21", "mood": 3, "energy": 3, "sleep_hours": 6}, timeout=15)
check("B cannot insert a row for A", r.status_code in (401, 403))

r = httpx.post(f"{rest}/daily_checkins", headers=ha, json={"mother_id": uid_a, "checkin_date": "2026-01-22", "mood": 9, "energy": 3, "sleep_hours": 6}, timeout=15)
check("Out-of-range mood is rejected by the database", r.status_code in (400, 422))

r = httpx.get(f"{rest}/daily_checkins", headers={"apikey": KEY}, params={"select": "*"}, timeout=15)
check("No token: no access to check-ins", r.status_code in (401, 403) or r.json() == [])

print(f"\n{sum(results)}/{len(results)} checks passed")
sys.exit(0 if all(results) else 1)
