"""Local synthetic-mode tests. No Supabase network calls or participant data."""
import os
import tempfile
import unittest
from datetime import date
from pathlib import Path
from unittest.mock import AsyncMock, patch

from fastapi.testclient import TestClient
from app.main import app
from app import main, supabase_auth
from app.services import context_features as cf, hybrid, rules

PROFILE = {"delivery_date": "2026-10-01", "delivery_type": "vaginal", "first_child": True,
           "feeding_type": "mixed", "support_level": "sometimes", "support_topics": ["sleep", "stress", "baby_care"],
           "consent_version": "dev-0"}
ROWS = [{"checkin_date": f"2026-12-{d:02d}", "mood": 3, "energy": 2,
         "sleep_hours": 3.5, "stress": 4, "loneliness": 4, "pain": 0} for d in range(1, 6)]
AS_OF = date(2026, 12, 5)
CTX = ("https://example.supabase.co", {"Authorization": "Bearer fictional"}, "test-id")


class FakeModel:
    def predict_proba(self, records):
        return [[0.1, 0.9] if r["recommendation_id"] == "2" else [0.5, 0.5] for r in records]


class BrokenModel:
    def predict_proba(self, records):
        raise ValueError("broken")


class HybridTests(unittest.TestCase):
    def setUp(self):
        self.catalog = rules.load_catalog()
        self.ctx = cf.context(PROFILE, ROWS, AS_OF, {"2": [4, 5]}, {"1"})

    def test_all_24_draft_items_preserved(self):
        self.assertEqual(len(self.catalog), 24)
        self.assertTrue(all(c["status"] == "draft" and c["content_ar"] for c in self.catalog))

    def test_shared_features_and_missing(self):
        item = self.catalog[1]
        f = cf.item_features(self.ctx, item)
        self.assertEqual(f["days_postpartum"], 65)
        self.assertEqual(f["latest_pain"], 0)
        self.assertEqual(f["latest_pain_missing"], 0)
        self.assertEqual(f["available_minutes_missing"], 1)
        self.assertEqual(f["prior_rating_mean"], 4.5)
        self.assertEqual(f["prior_rating_count"], 2)
        self.assertNotIn("mother_id", f)
        self.assertNotIn("delivery_date", f)

    def test_filter_blocks_review_required_and_unknown_support(self):
        ctx = cf.context({**PROFILE, "support_level": "rarely"}, ROWS, AS_OF)
        ids = {i["recommendation_id"] for i, _, _ in cf.candidates(ctx, self.catalog)}
        self.assertNotIn("15", ids)
        self.assertNotIn("3", ids)
        self.assertNotIn("16", ids)

    def test_education_uses_explicit_preference(self):
        ids = {i["recommendation_id"] for i, _, _ in cf.candidates(self.ctx, self.catalog)}
        self.assertIn("7", ids)
        self.assertNotIn("22", ids)

    def test_empty_checkins_and_explicit_safety_block(self):
        self.assertEqual(cf.candidates(cf.context(PROFILE, [], AS_OF), self.catalog), [])
        self.assertEqual(hybrid.rank(self.ctx, self.catalog, safety_blocked=True), [])

    def test_no_candidates_without_needs_or_topics(self):
        rows = [{**r, "energy": 4, "sleep_hours": 8, "stress": 1, "loneliness": 1} for r in ROWS]
        ctx = cf.context({**PROFILE, "support_topics": []}, rows, AS_OF)
        self.assertEqual(hybrid.rank(ctx, self.catalog), [])

    def test_filtered_ranking_and_explanations(self):
        recs = hybrid.rank(self.ctx, self.catalog, loaded=(FakeModel(), {"selected_model": "logistic_regression"}))
        self.assertEqual(recs[0]["recommendation_id"], "2")
        eligible = {item["recommendation_id"] for item, _, _ in cf.candidates(self.ctx, self.catalog)}
        self.assertLessEqual(len(recs), 3)
        self.assertTrue(all(r["recommendation_id"] in eligible and r["reason"] for r in recs))
        self.assertTrue(all(r["engine_version"].startswith("hybrid-demo") for r in recs))

    def test_fallback_same_candidate_filter(self):
        result = hybrid.rank(self.ctx, self.catalog, loaded=(BrokenModel(), {"selected_model": "logistic_regression"}))
        self.assertEqual(result, hybrid.rank(self.ctx, self.catalog, loaded=(None, None)))
        self.assertTrue(all(r["engine_version"] == "filtered-rules-demo-v1" for r in result))

    def test_missing_artifact_fallback(self):
        with tempfile.TemporaryDirectory() as folder:
            with patch.dict(os.environ, {"RANKER_PATH": str(Path(folder) / "missing.joblib")}):
                self.assertEqual(hybrid.load_ranker(self.catalog), (None, None))

    def test_actual_trained_artifact_if_present(self):
        if not hybrid.DEFAULT_MODEL.exists():
            self.skipTest("Train local synthetic model first")
        model, manifest = hybrid.load_ranker(self.catalog)
        self.assertIsNotNone(model)
        result = hybrid.rank(self.ctx, self.catalog, loaded=(model, manifest))
        self.assertEqual(len(result), 3)
        self.assertTrue(all(r["engine_version"].startswith("hybrid-demo") for r in result))
        altered = [dict(r) for r in self.catalog]
        altered[0]["duration_minutes"] = "999"
        self.assertEqual(hybrid.load_ranker(altered), (None, None))

    def test_prior_ratings_ignore_unknown(self):
        history = [{"history_id": 1, "recommendation_id": "2"}, {"history_id": 2, "recommendation_id": "2"}]
        self.assertEqual(cf.prior_feedback_by_item(history, {1: {"helpful": 5}, 2: {"helpful": None}}), {"2": [5]})


class ApiTests(unittest.TestCase):
    def setUp(self):
        app.dependency_overrides[supabase_auth.verified_context] = lambda: CTX
        self.addCleanup(app.dependency_overrides.clear)
        self.client = TestClient(app)

    def test_hybrid_route_requires_explicit_fictional_mode(self):
        with patch.dict(os.environ, {"RECOMMENDER_MODE": "hybrid-demo", "FICTIONAL_DATA_ONLY": "false"}), \
             patch.object(main, "fetch_checkins", AsyncMock(return_value=ROWS[::-1])), \
             patch.object(main, "fetch_history", AsyncMock(return_value=[])):
            response = self.client.get("/recommendations/today")
        self.assertEqual(response.status_code, 503)

    def test_hybrid_route_keeps_response_and_history_contract(self):
        async def write_history(context, items):
            self.assertEqual(context, CTX)
            self.assertLessEqual(len(items), 3)
            return [{**r, "history_id": 100 + i} for i, r in enumerate(items)]
        with patch.dict(os.environ, {"RECOMMENDER_MODE": "hybrid-demo", "FICTIONAL_DATA_ONLY": "true"}), \
             patch.object(main, "fetch_checkins", AsyncMock(return_value=ROWS[::-1])), \
             patch.object(main, "fetch_profile", AsyncMock(return_value=PROFILE)) as profile_call, \
             patch.object(main, "fetch_history", AsyncMock(return_value=[])), \
             patch.object(main, "fetch_feedback", AsyncMock(return_value={})), \
             patch.object(main, "create_history", AsyncMock(side_effect=write_history)), \
             patch.object(hybrid, "load_ranker", return_value=(FakeModel(), {"selected_model": "logistic_regression"})):
            response = self.client.get("/recommendations/today")
        self.assertEqual(response.status_code, 200)
        profile_call.assert_awaited_once_with(CTX)
        recs = response.json()["recommendations"]
        self.assertEqual(len(recs), 3)
        self.assertTrue(all(r["history_id"] is not None and r["feedback"] is None for r in recs))

    def test_legacy_mode_does_not_request_new_profile(self):
        with patch.dict(os.environ, {"RECOMMENDER_MODE": "rules"}), \
             patch.object(main, "fetch_checkins", AsyncMock(return_value=ROWS[::-1])), \
             patch.object(main, "fetch_history", AsyncMock(return_value=[])), \
             patch.object(main, "fetch_feedback", AsyncMock(return_value={})), \
             patch.object(main, "create_history", AsyncMock(return_value=[])), \
             patch.object(main, "fetch_profile", AsyncMock()) as profile_call:
            response = self.client.get("/recommendations/today")
        self.assertEqual(response.status_code, 200)
        self.assertTrue(all(r["engine_version"] == "rules-0.1" for r in response.json()["recommendations"]))
        profile_call.assert_not_awaited()


if __name__ == "__main__":
    unittest.main()
