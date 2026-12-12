-- Supabase SQL Editor-এ পুরো ফাইলটি একবার চালান।
create table if not exists public.madrasah_status (
  madrasah_id integer primary key check (madrasah_id between 1 and 35),
  visited boolean not null default false,
  updated_at timestamptz not null default now()
);
create table if not exists public.live_location (
  id integer primary key check (id = 1),
  lat double precision,
  lng double precision,
  accuracy double precision,
  sharing boolean not null default false,
  updated_at timestamptz not null default now(),
  constraint valid_lat check (lat is null or lat between -90 and 90),
  constraint valid_lng check (lng is null or lng between -180 and 180)
);
insert into public.madrasah_status(madrasah_id,visited)
select generate_series(1,35), false on conflict (madrasah_id) do nothing;
insert into public.live_location(id,sharing) values(1,false) on conflict(id) do nothing;
alter table public.madrasah_status enable row level security;
alter table public.live_location enable row level security;
drop policy if exists "Public can read visit status" on public.madrasah_status;
create policy "Public can read visit status" on public.madrasah_status for select to anon, authenticated using (true);
drop policy if exists "Admins can update visit status" on public.madrasah_status;
create policy "Admins can update visit status" on public.madrasah_status for all to authenticated using (true) with check (true);
drop policy if exists "Public can read live location" on public.live_location;
create policy "Public can read live location" on public.live_location for select to anon, authenticated using (true);
drop policy if exists "Admins can update live location" on public.live_location;
create policy "Admins can update live location" on public.live_location for all to authenticated using (true) with check (true);
-- Realtime publication-এ দুই টেবিল যোগ করুন
alter publication supabase_realtime add table public.madrasah_status;
alter publication supabase_realtime add table public.live_location;
