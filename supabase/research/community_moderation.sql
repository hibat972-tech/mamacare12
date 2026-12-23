-- Run SELECT only in the SQL editor of rafiqa-dev; use fictional test content.
-- Do not blindly approve messages. Never expose this queue to the community.
select post_id, parent_id, body, status, created_at,
 (select count(*) from public.demo_community_reports r where r.post_id=p.post_id) as reports
from public.demo_community_posts p
where status='pending' or exists(select 1 from public.demo_community_reports r where r.post_id=p.post_id)
order by created_at desc;
-- After review, run ONE statement with a verified post_id:
-- update public.demo_community_posts set status='approved' where post_id=123 and status='pending';
-- update public.demo_community_posts set status='rejected' where post_id=123 and status='pending';
-- update public.demo_community_posts set status='hidden' where post_id=123;
