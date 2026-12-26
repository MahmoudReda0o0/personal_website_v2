-- The website shows Mahmoud's WhatsApp, LinkedIn, GitHub and email.
-- Visitors may read those four columns and nothing else in this table;
-- the "admin write" policy still covers the admin.
revoke all on public.social_media from anon;
grant select (whats_app, linkedin, github, email) on public.social_media to anon;

create policy "Visitors see the public links"
on public.social_media for select to anon
using (true);
