"""Regression checks for the new bilingual, contextual and research-demo features."""
import csv
import json
import os
import sys
import tempfile
import unittest
from datetime import date
from pathlib import Path
from unittest.mock import AsyncMock, patch
from fastapi.testclient import TestClient
from app import main, supabase_auth
from app.services import context_features as cf, hybrid, localization, rules

TODAY = date.today()
ROWS = [{"checkin_date": TODAY.isoformat(), "mood": 3, "energy": 2, "sleep_hours": 6,
         "stress": 4, "loneliness": 3, "pain": 0, "available_minutes": 5,
         "support_now": False, "preferred_type": "informational", "focus_topic": "sleep"}]
PROFILE = {"consent_version": "dev-0", "support_level": "always", "support_topics": ["baby_care"],
           "delivery_date": "2025-01-01", "demo_research_opt_in": True}
CONTEXT = ("https://example.invalid", {}, "fictional")
CATALOG = rules.load_catalog()

class CoreTests(unittest.TestCase):
    def test_all_translations(self):
        for item in CATALOG:
            self.assertTrue(item["title_en"] and item["content_en"])
            card = localization.card(rules.presentation_fields(item),"en")
            self.assertEqual(card["content"], item["content_en"])
            self.assertNotIn("source_url", card)
        self.assertEqual(len(CATALOG),24)

    def test_context_filter(self):
        ctx = cf.context(PROFILE, ROWS, TODAY)
        candidates = cf.candidates(ctx,CATALOG)
        self.assertTrue(candidates)
        for item, _, _ in candidates:
            self.assertEqual(item["recommendation_type"], "informational")
            self.assertLessEqual(int(item["duration_minutes"]), 5)
            self.assertEqual(item["requires_support"], "false")
        self.assertIn("time", cf.explanation_codes(ctx,candidates[0][0]))
        unavailable = cf.context(PROFILE, [{**ROWS[0], "available_minutes": 0}], TODAY)
        self.assertEqual(cf.candidates(unavailable,CATALOG), [])
        no_helper = cf.context(PROFILE, [{**ROWS[0], "preferred_type": "any", "focus_topic": "loneliness", "available_minutes": 60}], TODAY)
        self.assertTrue(all(i["requires_support"]=="false" for i,_,_ in cf.candidates(no_helper,CATALOG)))

    def test_yesterday_context_is_unknown(self):
        ctx = cf.context(PROFILE, [{**ROWS[0], "checkin_date":"2020-01-01"}], TODAY)
        self.assertEqual(ctx["base"]["available_minutes_missing"],1)
        self.assertEqual(ctx["base"]["support_now"],"unknown")

    def test_english_reason(self):
        ctx = cf.context(PROFILE,ROWS,TODAY)
        recs=hybrid.rank(ctx,CATALOG,loaded=(None,None))
        for r in recs:
            localized = localization.card(r,"en")
            self.assertTrue(localized["reason"])
            self.assertFalse(any("\u0600" <= ch <= "\u06ff" for ch in localized["reason"]))

    def test_demo_export_and_shadow(self):
        sys.path.insert(0, str(Path(__file__).resolve().parents[2]/"ml"))
        from prepare_demo_feedback import load_export
        from retrain_demo_feedback import train_shadow
        import pandas as pd
        ctx = cf.context(PROFILE,ROWS,TODAY)
        item = cf.candidates(ctx,CATALOG)[0][0]
        f = cf.item_features(ctx,item)
        rows = []
        for u in range(1,13):
            for d in range(1,9):
                rows.append({"research_mother_id":u,"exposure_day":f"2026-01-{d:02d}",
                    "recommendation_id":item["recommendation_id"],"content_version":"content-v3",
                    "feature_version":cf.FEATURE_VERSION,"catalogue_hash":hybrid.catalog_digest(CATALOG),
                    "feature_snapshot":json.dumps(f),"helpful":5 if d%2 else 1,
                    "baseline_score":2,"ranking_score":0.5,"tried":"true","suitable":"true"})
        rows.append({**rows[0], "exposure_day":"2026-02-01","helpful":""})
        with tempfile.TemporaryDirectory() as temp:
            path=Path(temp)/"feedback.csv"
            with path.open("w",encoding="utf8",newline="") as out:
                w=csv.DictWriter(out,list(rows[0]));w.writeheader();w.writerows(rows)
            obs=load_export(path)
            self.assertEqual(len(obs),97)
            self.assertIsNone(obs[-1]["helpful_label"])
            df=pd.DataFrame([r for r in obs if r["helpful_label"] is not None]).drop(columns=["rating","tried","suitable","ranking_score"])
            model, result=train_shadow(df)
            self.assertIn("ndcg@3",result["test"]["shadow_logistic"])
            from research_dashboard import build
            self.assertIn("Fictional opt-in accounts",build(obs))
            self.assertNotIn("feature_snapshot",build(obs))

class ApiTests(unittest.TestCase):
    def setUp(self):
        main.app.dependency_overrides[supabase_auth.verified_context]=lambda:CONTEXT
        self.addCleanup(main.app.dependency_overrides.clear)
        self.client=TestClient(main.app)

    def test_exposure_snapshot_and_localization(self):
        for enabled in (True,False):
            with patch.dict(os.environ,{"RECOMMENDER_MODE":"hybrid-demo","FICTIONAL_DATA_ONLY":"true"}), \
                 patch.object(main,"fetch_checkins",AsyncMock(return_value=ROWS)), \
                 patch.object(main,"fetch_profile",AsyncMock(return_value={**PROFILE,"demo_research_opt_in":enabled})), \
                 patch.object(main,"fetch_history",AsyncMock(return_value=[])), \
                 patch.object(main,"fetch_feedback",AsyncMock(return_value={})), \
                 patch.object(main,"create_history",AsyncMock(side_effect=lambda c,items: [{**item,"history_id":i+1} for i,item in enumerate(items)])) as write, \
                 patch.object(hybrid,"load_ranker",return_value=(None,None)):
                response=self.client.get(f"/recommendations/today?lang=en&local_day={TODAY.isoformat()}")
                self.assertEqual(response.status_code,200,response.text)
                self.assertTrue(response.json()["recommendations"])
                for item in write.call_args.args[1]:
                    snapshot=item["feature_snapshot"]
                    self.assertEqual(item["demo_research_at_show"],enabled)
                    if enabled:
                        self.assertIsInstance(snapshot,dict)
                        self.assertNotIn("mother_id",snapshot)
                        self.assertNotIn("delivery_date",snapshot)
                    else:
                        self.assertIsNone(snapshot)
                for card in response.json()["recommendations"]:
                    self.assertNotIn("feature_snapshot",card)
                    self.assertTrue(card["content"])
                    self.assertTrue(card["history_id"])
                    self.assertTrue(card["explanations"])

    def test_library_localized_and_invalid_language(self):
        with patch.dict(os.environ,{"RECOMMENDER_MODE":"hybrid-demo","FICTIONAL_DATA_ONLY":"true"}), \
             patch.object(main,"fetch_profile",AsyncMock(return_value=PROFILE)):
            response=self.client.get("/library?lang=en")
            self.assertEqual(response.status_code,200)
            self.assertEqual(len(response.json()["items"]),9)
            self.assertTrue(all(i["content"] and i["recommendation_type"]=="informational" and "source_url" not in i for i in response.json()["items"]))
            self.assertEqual(self.client.get("/library?lang=xx").status_code,422)

    def test_invalid_screening_input(self):
        self.assertEqual(self.client.post("/screening/epds",json={"answers":[1]}).status_code,422)

if __name__ == "__main__":
    unittest.main()
