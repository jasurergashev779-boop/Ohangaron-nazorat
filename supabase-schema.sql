-- ============================================================
-- OHANGARON NAZORAT — Supabase sxemasi
-- Supabase loyihangizda: SQL Editor -> New query -> shu faylni
-- to'liq joylashtiring -> RUN tugmasini bosing.
-- ============================================================

create extension if not exists pgcrypto;

-- ---------- JADVALLAR ----------

create table public.facilities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  type text not null check (type in ('maktab','bogcha')),
  region text not null default 'Ohangaron',
  x numeric not null,
  y numeric not null,
  address text,
  phone text
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('muassasa','bolim','boshqarma','vazirlik')),
  facility_id uuid references public.facilities(id),
  display_name text,
  region text not null default 'Ohangaron'
);

create table public.issues (
  id uuid primary key default gen_random_uuid(),
  facility_id uuid not null references public.facilities(id),
  category text not null check (category in ('elektr','santexnik','gaz','suv','tamirlash')),
  description text not null,
  status text not null default 'yangi' check (status in ('yangi','jarayonda','bajarildi')),
  priority text not null default 'orta' check (priority in ('yuqori','orta','past')),
  reported_by text,
  reported_at timestamptz not null default now(),
  assigned_to text,
  resolved_at timestamptz,
  photos text[] default '{}',
  resolved_photos text[] default '{}',
  created_by uuid references auth.users(id)
);

-- ---------- YORDAMCHI FUNKSIYALAR (RLS ichida cheksiz aylanishning oldini oladi) ----------

create or replace function public.my_role() returns text
language sql security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid();
$$;

create or replace function public.my_facility() returns uuid
language sql security definer set search_path = public as $$
  select facility_id from public.profiles where id = auth.uid();
$$;

-- ---------- ROW LEVEL SECURITY ----------

alter table public.facilities enable row level security;
alter table public.profiles enable row level security;
alter table public.issues enable row level security;

create policy "facilities_select_all" on public.facilities
  for select using (auth.role() = 'authenticated');

create policy "profiles_select_own" on public.profiles
  for select using (id = auth.uid());
create policy "profiles_select_staff" on public.profiles
  for select using (public.my_role() in ('bolim','boshqarma','vazirlik'));

create policy "issues_select" on public.issues
  for select using (
    public.my_role() in ('bolim','boshqarma','vazirlik')
    or facility_id = public.my_facility()
  );

create policy "issues_insert_muassasa" on public.issues
  for insert with check (facility_id = public.my_facility());

create policy "issues_update_bolim" on public.issues
  for update using (public.my_role() = 'bolim')
  with check (public.my_role() = 'bolim');

-- ---------- OHANGARON TUMANI UCHUN BOSHLANG'ICH MA'LUMOTLAR ----------

insert into public.facilities (name, type, region, x, y, address, phone) values
('16-maktab','maktab','Ohangaron',32,28,'Ohangaron sh., Mustaqillik ko''ch. 16','+998701112116'),
('4-maktab','maktab','Ohangaron',55,20,'Ohangaron sh., Navoiy ko''ch. 4','+998701112104'),
('9-son bog''cha','bogcha','Ohangaron',68,34,'Ohangaron t., Do''stlik MFY','+998701112109'),
('21-maktab','maktab','Ohangaron',24,55,'Ohangaron t., Gulbog'' MFY','+998701112121'),
('3-son bog''cha','bogcha','Ohangaron',47,47,'Ohangaron t., Bunyodkor MFY','+998701112103'),
('12-maktab','maktab','Ohangaron',62,58,'Ohangaron t., Yangiobod MFY','+998701112112'),
('7-son bog''cha','bogcha','Ohangaron',40,68,'Ohangaron t., Chinor MFY','+998701112107'),
('27-maktab','maktab','Ohangaron',76,62,'Ohangaron t., Sanoat MFY','+998701112127'),
('1-son bog''cha','bogcha','Ohangaron',18,38,'Ohangaron sh., Markaz','+998701112101'),
('5-maktab','maktab','Ohangaron',58,78,'Ohangaron t., Oltintepa MFY','+998701112105');

-- ---------- FAYL SAQLASH (rasm/video) ----------

insert into storage.buckets (id, name, public)
values ('issue-media','issue-media', false)
on conflict (id) do nothing;

create policy "issue_media_read" on storage.objects
  for select using (bucket_id = 'issue-media' and auth.role() = 'authenticated');

create policy "issue_media_upload" on storage.objects
  for insert with check (bucket_id = 'issue-media' and auth.role() = 'authenticated');

-- ---------- FOYDALANUVCHI AVTOMATIK PROFIL YARATISH ----------
-- Authentication -> Add user paytida "User Metadata" maydoniga JSON kiritilsa
-- (masalan {"role":"muassasa","facility_name":"16-maktab"} yoki
--  {"role":"bolim","display_name":"Ohangaron tumani bo'limi"}),
-- profiles jadvaliga qator qo'lda YOZILMASDAN o'zi qo'shiladi.

create or replace function public.handle_new_user()
returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_role text := coalesce(new.raw_user_meta_data->>'role', 'muassasa');
  v_facility_name text := new.raw_user_meta_data->>'facility_name';
  v_display_name text := coalesce(new.raw_user_meta_data->>'display_name', v_facility_name, v_role);
  v_facility_id uuid;
begin
  if v_facility_name is not null then
    select id into v_facility_id from public.facilities where name = v_facility_name limit 1;
  end if;
  insert into public.profiles (id, role, facility_id, display_name)
  values (new.id, v_role, v_facility_id, v_display_name)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================================
-- TAYYOR. Endi Authentication bo'limida foydalanuvchilar yarating —
-- SETUP-QOLLANMA.md dagi 4-qadamga qarang (endi 5-qadam kerak emas).
-- ============================================================
