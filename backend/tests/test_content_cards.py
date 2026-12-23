import unittest
from datetime import date
from app.services import context_features, hybrid, rules


class ContentCardsTests(unittest.TestCase):
    def setUp(self):
        self.catalog = rules.load_catalog()

    def test_content_contract(self):
        self.assertEqual(len(self.catalog), 24)
        self.assertEqual(len({item["recommendation_id"] for item in self.catalog}), 24)
        for item in self.catalog:
            self.assertEqual(item["status"], "draft")
            self.assertTrue(item["title_ar"] and item["content_ar"])
            self.assertEqual(item["content_version"], "content-v3")
            self.assertIn(item["recommendation_type"], {"informational", "actionable"})
            if item["category"] == "educational":
                self.assertEqual(item["recommendation_type"], "informational")
                self.assertTrue(item["source_url"].startswith("https://"))
                self.assertTrue(item["source_name"])

    def test_public_fields_do_not_include_sources(self):
        for item in self.catalog:
            card = rules.presentation_fields(item)
            self.assertEqual(card["title_ar"], item["title_ar"])
            self.assertEqual(card["content_ar"], item["content_ar"])
            self.assertNotIn("source_name", card)
            self.assertNotIn("source_url", card)
            self.assertNotIn("eligibility", card)

    def test_legacy_catalog_compatibility(self):
        old = {"recommendation_id": "7", "category": "educational", "content_ar": "text"}
        card = rules.presentation_fields(old)
        self.assertEqual(card["title_ar"], "")
        self.assertEqual(card["recommendation_type"], "informational")
        self.assertEqual(card["content_version"], "content-v1")

    def test_baseline_cards_show_title_without_source(self):
        recs = rules.recommend({"low_sleep_days_5d": 3}, self.catalog)
        self.assertTrue(recs)
        self.assertTrue(all(r["title_ar"] and r["recommendation_type"] == "actionable" for r in recs))
        self.assertTrue(all("source_url" not in r and "source_name" not in r for r in recs))

    def test_hybrid_education_direct_content_without_source(self):
        checkins = [{"mood": 3, "energy": 3, "stress": 3, "loneliness": 3, "sleep_hours": 6, "pain": 0}]
        profile = {"support_topics": ["sleep", "baby_care"], "support_level": "sometimes"}
        ctx = context_features.context(profile, checkins, date(2026, 12, 23))
        class FakeModel:
            def predict_proba(self, features):
                return [[0.2, 0.8] for _ in features]
        recs = hybrid.rank(ctx, self.catalog, loaded=(FakeModel(), {"selected_model": "logistic_regression"}))
        self.assertTrue(recs)
        self.assertTrue(all(r["recommendation_type"] == "informational" and r["title_ar"] for r in recs))
        self.assertTrue(all("source_url" not in r and "source_name" not in r for r in recs))
        self.assertTrue(any(r["recommendation_id"] == "7" and "ظهره" in r["content_ar"] for r in recs))


if __name__ == "__main__":
    unittest.main()
