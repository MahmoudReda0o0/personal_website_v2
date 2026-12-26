-- Projects shown on the website, managed from the admin app.
-- Visitors read the visible ones; only the admin (public.is_admin) writes.

do $$
begin
  if to_regprocedure('public.is_admin()') is null then
    raise exception 'public.is_admin() is missing: it guards every write below';
  end if;
end $$;

create table public.projects (
  id bigint generated always as identity primary key,
  -- Name in links, e.g. "blue-hr".
  slug text not null unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  name_en text not null check (btrim(name_en) <> ''),
  -- Empty Arabic text falls back to the English one on the site.
  name_ar text not null default '',
  about_en text not null default '',
  about_ar text not null default '',
  -- "The hard part": the one problem worth reading about.
  story_en text not null default '',
  story_ar text not null default '',
  -- "My part", for work done in a team.
  role_en text not null default '',
  role_ar text not null default '',
  stack text[] not null default '{}',
  icon_url text,
  images text[] not null default '{}',
  github_url text,
  app_store_url text,
  play_store_url text,
  website_url text,
  in_progress boolean not null default false,
  is_visible boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index projects_order_idx on public.projects (sort_order, id);

create function public.projects_touch()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end $$;

create trigger projects_touch
before update on public.projects
for each row execute function public.projects_touch();

-- New tables are not open to the Data API by default: say who may do what,
-- then let the policies pick the rows.
alter table public.projects enable row level security;
revoke all on public.projects from anon, authenticated;
grant select on public.projects to anon, authenticated;
grant insert, update, delete on public.projects to authenticated;

create policy "Everyone sees visible projects"
on public.projects for select to anon, authenticated
using (is_visible);

create policy "Admin sees every project"
on public.projects for select to authenticated
using ((select public.is_admin()));

create policy "Admin adds projects"
on public.projects for insert to authenticated
with check ((select public.is_admin()));

create policy "Admin edits projects"
on public.projects for update to authenticated
using ((select public.is_admin()))
with check ((select public.is_admin()));

create policy "Admin deletes projects"
on public.projects for delete to authenticated
using ((select public.is_admin()));

-- Icons and screenshots. A public bucket: anyone can open a picture by its
-- link, only the admin can add, list or remove files.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'project-images', 'project-images', true, 5242880,
  array['image/png', 'image/jpeg', 'image/webp']
)
on conflict (id) do nothing;

create policy "Admin lists project images"
on storage.objects for select to authenticated
using (bucket_id = 'project-images' and (select public.is_admin()));

create policy "Admin uploads project images"
on storage.objects for insert to authenticated
with check (bucket_id = 'project-images' and (select public.is_admin()));

create policy "Admin deletes project images"
on storage.objects for delete to authenticated
using (bucket_id = 'project-images' and (select public.is_admin()));

-- The projects to start with, from his CV (ai_context) and his repos.
-- Everything here can be edited, reordered or hidden from the admin app.
insert into public.projects
  (sort_order, is_visible, in_progress, slug, name_en, name_ar, stack,
   github_url, about_en, about_ar, role_en, role_ar, story_en, story_ar)
values
  (0, true, false, 'service-booking-apps',
   'Service booking apps', 'تطبيقات حجز الخدمات',
   array['Flutter', 'Odoo API', 'HyperPay'], null,
   'Saudi apps for booking cleaners, cooks and other workers by the hour or per person. Live on Google Play and the App Store.',
   'تطبيقات للسوق السعودي لحجز عمال النظافة والطبخ وغيرهم بالساعة أو بالفرد، منشورة على Google Play و App Store.',
   'At Excellent Protection, in a team of 10: HyperPay payments, biometric login, new features end to end, and the releases to both stores.',
   'في Excellent Protection ضمن فريق من 10: مدفوعات HyperPay، والدخول بالبصمة، وميزات جديدة من البداية للنهاية، والنشر على المتجرين.',
   '', ''),
  (1, true, false, 'wird', 'Wird', 'ورد',
   array['Flutter', 'Bloc', 'Supabase'],
   'https://github.com/MahmoudReda0o0/wird',
   'Azkar, prayer times and a qibla compass for Android. It needs no internet.',
   'أذكار ومواقيت صلاة وبوصلة قبلة على أندرويد، ويعمل بدون إنترنت.',
   '', '',
   'The adhan has to sound when nobody opens the app and the phone is on silent. Wird schedules ten days of adhans ahead, renews them every day in the background, and can play them on the alarm volume.',
   'يجب أن يعمل الأذان حتى لو لم يُفتح التطبيق وكان الهاتف صامتًا. لذلك يجدول ورد أذان عشرة أيام مقدمًا، ويجدده يوميًا في الخلفية، ويمكنه تشغيله على صوت المنبّه.'),
  (2, true, false, 'blue-hr', 'Blue HR', '',
   array['Flutter', 'GetX'], null,
   'Tracks workers'' daily check-in and check-out.',
   'يتابع حضور وانصراف العمال يوميًا.',
   'The check-in timer, the notifications list, and the move from setState to GetX controllers.',
   'عدّاد الحضور، وقائمة الإشعارات، والانتقال من setState إلى GetX.',
   '', ''),
  -- Hidden until he decides to show it: the repo is private.
  (3, false, true, 'zoom-store-admin', 'Zoom Store Admin', '',
   array['Flutter', 'Bloc', 'Dio'], null,
   'The admin app for a men''s fashion store: orders, payments, stock and support.',
   'تطبيق إدارة متجر أزياء رجالي: الطلبات والمدفوعات والمخزون والدعم.',
   'Built alone.', 'بنيته وحدي.',
   'Each admin sees only what their account allows. Home, search and the router all read one permission list, so no screen slips through.',
   'كل مسؤول يرى ما يسمح به حسابه فقط. الرئيسية والبحث والتنقل تقرأ كلها قائمة صلاحيات واحدة.'),
  (4, true, false, 'amal-charity', 'Amal Charity', '',
   array['Flutter'], null,
   'Family records for a charity, with a different view for managers, assistants and visitors. Donations by Vodafone Cash and InstaPay.',
   'سجلات الأسر لجمعية خيرية، بصلاحيات مختلفة للمدير والمساعد والزائر، وتبرعات بفودافون كاش وإنستاباي.',
   'Freelance, 2024.', 'عمل حر، 2024.', '', ''),
  (5, true, false, 'anees', 'Anees', '',
   array['Flutter', 'Azure Speech AI'], null,
   'Speech games for children aged 1 to 3 with language delays. Azure AI scores their voice exercises.',
   'ألعاب نطق للأطفال من سنة إلى 3 سنوات ممن لديهم تأخر في الكلام، ويقيّم Azure AI تمارين الصوت.',
   'Graduation project, 2023.', 'مشروع التخرج، 2023.', '', ''),
  -- Hidden: it may be the same app as Blue HR.
  (6, false, false, 'hr-attendance-payroll', 'HR Attendance & Payroll', '',
   array['Flutter', 'Odoo API', 'Firebase'], null,
   'Check-in and check-out by face recognition, with attendance, salary and deductions from Odoo.',
   'حضور وانصراف بالتعرف على الوجه، مع بيانات الحضور والراتب والخصومات من Odoo.',
   'Freelance, 2025.', 'عمل حر، 2025.', '', ''),
  (7, true, false, 'mivo', 'Mivo', 'ميفو',
   array['Flutter Web', 'Supabase', 'Gemini'],
   'https://github.com/MahmoudReda0o0/personal_website_v2/tree/main',
   'This site: an AI CV you can question.',
   'هذا الموقع: سيرة ذاتية تسألها.',
   '', '', '', '')
on conflict (slug) do nothing;
