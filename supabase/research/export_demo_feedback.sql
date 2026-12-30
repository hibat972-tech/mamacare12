-- DEVELOPMENT ONLY: run in authorized SQL Editor and export as CSV to
-- ml/data/demo_feedback.csv. No email, name, UUID, raw free text or dates of birth.
-- Pseudonymization is not anonymization; keep local and do not share or commit.
-- Includes only explicitly opted-in fictional accounts and versioned exposures.
-- Unrated rows are retained as exposures, not negative outcomes.
with opted as (
 select mother_id, dense_rank() over (order by mother_id) as research_mother_id
 from public.mother_profiles where consent_version='dev-0' and demo_research_opt_in
)
select o.research_mother_id, h.exposure_day, h.recommendation_id, h.content_version,
 h.model_version,h.engine_version,h.feature_version,h.catalogue_hash,h.displayed_language,
 h.rank,h.ranking_score,h.baseline_score,h.feature_snapshot,
 f.helpful,f.tried,f.suitable
from public.recommendation_history h
join opted o on o.mother_id=h.mother_id
left join public.recommendation_feedback f on f.history_id=h.history_id and f.mother_id=h.mother_id
where h.demo_research_at_show and h.feature_snapshot is not null
  and h.exposure_day is not null
order by o.research_mother_id,h.exposure_day,h.rank;
