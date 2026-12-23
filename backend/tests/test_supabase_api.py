"""Tests for the Supabase-protected routes. Supabase is replaced by a fake HTTP client (no network, no keys)."""
import httpx
import pytest
from fastapi.testclient import TestClient

from app import supabase_auth
from app.services import rules
from app.main import app

USER_ID = "11111111-1111-1111-1111-111111111111"


class FakeResponse:
    def __init__(self, status_code, body):
        self.status_code = status_code
        self._body = body

    def json(self):
        return self._body


def make_fake_client(auth_status=200, rows=None, raise_error=False, calls=None, history=None, feedback=None,
                     history_table_missing=False, posts=None):
    class FakeClient:
        def __init__(self, *a, **k):
            pass

        async def __aenter__(self):
            return self

        async def __aexit__(self, *a):
            return False

        async def get(self, url, headers=None, params=None):
            if calls is not None:
                calls.append((url, params))
            if raise_error:
                raise httpx.ConnectError("down")
            if url.endswith("/auth/v1/user"):
                return FakeResponse(auth_status, {"id": USER_ID} if auth_status == 200 else {})
            if url.endswith("/recommendation_history"):
                return FakeResponse(404, {}) if history_table_missing else FakeResponse(200, history or [])
            if url.endswith("/recommendation_feedback"):
                return FakeResponse(200, feedback or [])
            return FakeResponse(200, rows or [])

        async def post(self, url, headers=None, json=None, params=None):
            if posts is not None:
                posts.append((url, json, headers))
            if url.endswith("/recommendation_history"):
                if history_table_missing:
                    return FakeResponse(404, {})
                return FakeResponse(201, [{**item, "history_id": 100 + i} for i, item in enumerate(json)])
            return FakeResponse(201, [])

    return FakeClient


@pytest.fixture(autouse=True)
def env(monkeypatch):
    monkeypatch.setenv("RECOMMENDER_MODE", "rules")
    monkeypatch.setenv("FICTIONAL_DATA_ONLY", "false")
    monkeypatch.setenv("SUPABASE_URL", "https://example.supabase.co")
    monkeypatch.setenv("SUPABASE_PUBLISHABLE_KEY", "test-publishable-key")


@pytest.fixture
def client():
    return TestClient(app)


AUTH = {"Authorization": "Bearer test-token"}


@pytest.mark.parametrize("path", ["/demo/summary", "/recommendations/today"])
def test_no_token_is_rejected(client, path):
    assert client.get(path).status_code == 401


@pytest.mark.parametrize("path", ["/demo/summary", "/recommendations/today"])
def test_invalid_token_is_rejected(client, monkeypatch, path):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(auth_status=401))
    assert client.get(path, headers=AUTH).status_code == 401


def test_auth_service_down_gives_503(client, monkeypatch):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(raise_error=True))
    assert client.get("/demo/summary", headers=AUTH).status_code == 503


def test_missing_configuration_gives_503(client, monkeypatch):
    monkeypatch.delenv("SUPABASE_URL")
    assert client.get("/demo/summary", headers=AUTH).status_code == 503


def test_empty_summary(client, monkeypatch):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(rows=[]))
    body = client.get("/demo/summary", headers=AUTH).json()
    assert body["days_recorded"] == 0 and body["mood_mean"] is None


def test_summary_filters_by_own_user_id(client, monkeypatch):
    calls = []
    rows = [{"mood": 4, "energy": 2, "sleep_hours": 6}, {"mood": 2, "energy": 4, "sleep_hours": 4}]
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(rows=rows, calls=calls))
    body = client.get("/demo/summary", headers=AUTH).json()
    assert body["mood_mean"] == 3.0 and body["sleep_mean"] == 5.0
    data_call = [c for c in calls if "daily_checkins" in c[0]][0]
    assert data_call[1]["mother_id"] == f"eq.{USER_ID}"


def test_recommendations_today_from_stored_checkins(client, monkeypatch):
    # five nights of low sleep, newest first as the database returns them
    rows = [{"mood": 3, "energy": 3, "sleep_hours": 3.5, "stress": None, "loneliness": None} for _ in range(5)]
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(rows=rows))
    body = client.get("/recommendations/today", headers=AUTH).json()
    assert body["summary"]["low_sleep_days_5d"] == 5
    assert body["recommendations"] and body["recommendations"][0]["category"] == "rest"


def test_recommendations_today_with_no_data(client, monkeypatch):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(rows=[]))
    assert client.get("/recommendations/today", headers=AUTH).json()["recommendations"] == []


def test_out_of_range_checkin_rejected_by_preview(client):
    bad = {"checkins": [{"mood": 9, "energy": 3, "sleep_hours": 6}]}
    assert client.post("/recommendations/preview", json=bad).status_code == 422
    bad = {"checkins": [{"mood": 3, "energy": 3, "sleep_hours": 30}]}
    assert client.post("/recommendations/preview", json=bad).status_code == 422


def test_cors_allows_local_flutter_web_port_only(client):
    ok = client.options("/demo/summary", headers={"Origin": "http://localhost:54321", "Access-Control-Request-Method": "GET"})
    assert ok.headers.get("access-control-allow-origin") == "http://localhost:54321"
    bad = client.options("/demo/summary", headers={"Origin": "http://evil.example", "Access-Control-Request-Method": "GET"})
    assert "access-control-allow-origin" not in bad.headers


LOW_SLEEP_ROWS = [{"mood": 3, "energy": 3, "sleep_hours": 3.5, "stress": None, "loneliness": None} for _ in range(5)]


def test_today_records_history_and_returns_history_ids(client, monkeypatch):
    posts = []
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(rows=LOW_SLEEP_ROWS, posts=posts))
    recs = client.get("/recommendations/today", headers=AUTH).json()["recommendations"]
    assert recs and all(r["history_id"] is not None and r["feedback"] is None for r in recs)
    url, body, headers = posts[0]
    assert url.endswith("/recommendation_history")
    assert all(item["mother_id"] == USER_ID for item in body)
    assert [item["rank"] for item in body] == list(range(1, len(body) + 1))
    assert headers["Authorization"] == "Bearer test-token"  # the user's own token, so Row Level Security applies


def test_today_reuses_todays_history_without_new_rows(client, monkeypatch):
    posts = []
    # Only two rest items, so the fake (which ignores date filters) cannot make a new item outrank them.
    full = rules.load_catalog()
    monkeypatch.setattr(rules, "load_catalog", lambda: [x for x in full if x["recommendation_id"] in ("1", "2")])
    history = [
        {"history_id": 7, "recommendation_id": "1"},
        {"history_id": 8, "recommendation_id": "2"},
        {"history_id": 9, "recommendation_id": "9"},
    ]
    feedback = [{"history_id": 7, "helpful": 4, "tried": True}]
    monkeypatch.setattr(
        supabase_auth.httpx, "AsyncClient",
        make_fake_client(rows=LOW_SLEEP_ROWS, history=history, feedback=feedback, posts=posts),
    )
    recs = client.get("/recommendations/today", headers=AUTH).json()["recommendations"]
    assert posts == []
    by_id = {r["recommendation_id"]: r for r in recs}
    assert by_id["1"]["history_id"] == 7 and by_id["1"]["feedback"] == {"helpful": 4, "tried": True}
    assert by_id["2"]["history_id"] == 8 and by_id["2"]["feedback"] is None


def test_today_still_works_when_history_table_is_missing(client, monkeypatch):
    monkeypatch.setattr(
        supabase_auth.httpx, "AsyncClient", make_fake_client(rows=LOW_SLEEP_ROWS, history_table_missing=True)
    )
    response = client.get("/recommendations/today", headers=AUTH)
    recs = response.json()["recommendations"]
    assert response.status_code == 200 and recs and all(r["history_id"] is None for r in recs)


def test_feedback_requires_token(client):
    assert client.post("/feedback", json={"history_id": 7, "helpful": 5}).status_code == 401


def test_feedback_is_saved_for_the_signed_in_mother(client, monkeypatch):
    posts = []
    monkeypatch.setattr(
        supabase_auth.httpx, "AsyncClient", make_fake_client(history=[{"history_id": 7}], posts=posts)
    )
    response = client.post("/feedback", json={"history_id": 7, "helpful": 5, "tried": True}, headers=AUTH)
    assert response.status_code == 200
    url, body, headers = posts[0]
    assert url.endswith("/recommendation_feedback")
    assert body == {"history_id": 7, "mother_id": USER_ID, "helpful": 5, "tried": True}
    assert "merge-duplicates" in headers["Prefer"]


def test_feedback_for_another_mothers_recommendation_is_refused(client, monkeypatch):
    posts = []
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(history=[], posts=posts))
    response = client.post("/feedback", json={"history_id": 999, "helpful": 1}, headers=AUTH)
    assert response.status_code == 404 and posts == []


@pytest.mark.parametrize("body", [{"history_id": 7}, {"history_id": 7, "helpful": 6}, {"history_id": 7, "helpful": 0}, {"helpful": 3}])
def test_invalid_feedback_is_rejected(client, monkeypatch, body):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_fake_client(history=[{"history_id": 7}]))
    assert client.post("/feedback", json=body, headers=AUTH).status_code == 422
