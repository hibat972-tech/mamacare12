"""Tests for the Supabase-protected routes. Supabase is replaced by a fake HTTP client (no network, no keys)."""
import httpx
import pytest
from fastapi.testclient import TestClient

from app import supabase_auth
from app.main import app

USER_ID = "11111111-1111-1111-1111-111111111111"


class FakeResponse:
    def __init__(self, status_code, body):
        self.status_code = status_code
        self._body = body

    def json(self):
        return self._body


def make_fake_client(auth_status=200, rows=None, raise_error=False, calls=None):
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
            return FakeResponse(200, rows or [])

    return FakeClient


@pytest.fixture(autouse=True)
def env(monkeypatch):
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
