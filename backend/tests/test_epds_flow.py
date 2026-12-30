"""EPDS screening: saving the result and the safety mode in /recommendations/today (Supabase replaced by a fake client)."""
import httpx
import pytest
from fastapi.testclient import TestClient

from app import supabase_auth
from app.main import app

USER_ID = "11111111-1111-1111-1111-111111111111"
AUTH = {"Authorization": "Bearer test-token"}
LOW_SLEEP_ROWS = [{"mood": 3, "energy": 3, "sleep_hours": 3.5, "stress": None, "loneliness": None} for _ in range(5)]


class FakeResponse:
    def __init__(self, status_code, body):
        self.status_code = status_code
        self._body = body

    def json(self):
        return self._body


def make_client(screenings=None, table_missing=False, posts=None):
    class FakeClient:
        def __init__(self, *a, **k):
            pass

        async def __aenter__(self):
            return self

        async def __aexit__(self, *a):
            return False

        async def get(self, url, headers=None, params=None):
            if url.endswith("/auth/v1/user"):
                return FakeResponse(200, {"id": USER_ID})
            if url.endswith("/epds_screenings"):
                return FakeResponse(404, {}) if table_missing else FakeResponse(200, screenings or [])
            if url.endswith("/daily_checkins"):
                return FakeResponse(200, LOW_SLEEP_ROWS)
            return FakeResponse(200, [])

        async def post(self, url, headers=None, json=None, params=None):
            if posts is not None:
                posts.append((url, json))
            if url.endswith("/epds_screenings"):
                return FakeResponse(404, {}) if table_missing else FakeResponse(201, [])
            if url.endswith("/recommendation_history"):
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


def use(monkeypatch, **kw):
    monkeypatch.setattr(supabase_auth.httpx, "AsyncClient", make_client(**kw))


def test_submit_requires_login(client):
    assert client.post("/screening/epds/submit", json={"answers": [0] * 10}).status_code == 401


def test_submit_rejects_bad_answers(client, monkeypatch):
    use(monkeypatch)
    assert client.post("/screening/epds/submit", json={"answers": [1, 2]}, headers=AUTH).status_code == 422
    assert client.post("/screening/epds/submit", json={"answers": [0] * 9 + [5]}, headers=AUTH).status_code == 422


def test_submit_stores_only_total_and_flags(client, monkeypatch):
    posts = []
    use(monkeypatch, posts=posts)
    body = client.post("/screening/epds/submit", json={"answers": [1] * 9 + [0]}, headers=AUTH).json()
    assert body["saved"] is True and body["safety_mode"] is False and body["safety"] is None
    url, stored = posts[0]
    assert url.endswith("/epds_screenings")
    assert stored == {"mother_id": USER_ID, "total_score": 9, "item10_flag": False, "safety_mode": False}


def test_item10_gives_safety_message_in_both_languages(client, monkeypatch):
    use(monkeypatch)
    ar = client.post("/screening/epds/submit", json={"answers": [0] * 9 + [1]}, headers=AUTH).json()
    en = client.post("/screening/epds/submit?lang=en", json={"answers": [0] * 9 + [1]}, headers=AUTH).json()
    assert ar["safety_mode"] is True and ar["safety"]["title"] == "نحن بجانبك"
    assert en["safety"]["title"] == "We are with you"
    assert ar["safety"]["reviewed"] is False


def test_result_is_returned_even_if_it_cannot_be_stored(client, monkeypatch):
    use(monkeypatch, table_missing=True)
    body = client.post("/screening/epds/submit", json={"answers": [0] * 9 + [3]}, headers=AUTH).json()
    assert body["safety_mode"] is True and body["saved"] is False and body["safety"]


def test_today_shows_no_suggestions_after_a_safety_screening(client, monkeypatch):
    posts = []
    use(monkeypatch, screenings=[{"safety_mode": True, "total_score": 5, "item10_flag": True, "screened_at": "2026-12-30T10:00:00Z"}], posts=posts)
    body = client.get("/recommendations/today", headers=AUTH).json()
    assert body["safety_mode"] is True and body["recommendations"] == []
    assert body["safety"]["title"] == "نحن بجانبك"
    assert not [p for p in posts if p[0].endswith("/recommendation_history")]


def test_today_is_normal_after_a_screening_without_safety_mode(client, monkeypatch):
    use(monkeypatch, screenings=[{"safety_mode": False, "total_score": 4, "item10_flag": False, "screened_at": "2026-12-30T10:00:00Z"}])
    body = client.get("/recommendations/today", headers=AUTH).json()
    assert "safety_mode" not in body and body["recommendations"]


def test_today_is_normal_when_screening_table_is_missing(client, monkeypatch):
    use(monkeypatch, table_missing=True)
    assert client.get("/recommendations/today", headers=AUTH).json()["recommendations"]


def test_latest_screening_endpoint(client, monkeypatch):
    use(monkeypatch, screenings=[{"safety_mode": True, "total_score": 12, "item10_flag": True, "screened_at": "2026-12-30T10:00:00Z"}])
    body = client.get("/screening/latest?lang=en", headers=AUTH).json()
    assert body["safety_mode"] is True and body["latest"]["total_score"] == 12 and body["safety"]["title"] == "We are with you"
    use(monkeypatch)
    body = client.get("/screening/latest", headers=AUTH).json()
    assert body == {"latest": None, "safety_mode": False, "safety": None}
