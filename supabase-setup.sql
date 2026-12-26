create table if not exists public.kayitlar (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.oring (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.kayitlar enable row level security;
alter table public.oring enable row level security;

create policy "Public read kayitlar" on public.kayitlar for select using (true);
create policy "Public insert kayitlar" on public.kayitlar for insert with check (true);
create policy "Public update kayitlar" on public.kayitlar for update using (true) with check (true);
create policy "Public delete kayitlar" on public.kayitlar for delete using (true);

create policy "Public read oring" on public.oring for select using (true);
create policy "Public insert oring" on public.oring for insert with check (true);
create policy "Public update oring" on public.oring for update using (true) with check (true);
create policy "Public delete oring" on public.oring for delete using (true);
