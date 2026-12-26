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

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on public.kayitlar to anon, authenticated;
grant select, insert, update, delete on public.oring to anon, authenticated;

alter table public.kayitlar enable row level security;
alter table public.oring enable row level security;

drop policy if exists "Public read kayitlar" on public.kayitlar;
drop policy if exists "Public insert kayitlar" on public.kayitlar;
drop policy if exists "Public update kayitlar" on public.kayitlar;
drop policy if exists "Public delete kayitlar" on public.kayitlar;
create policy "Public read kayitlar" on public.kayitlar for select using (true);
create policy "Public insert kayitlar" on public.kayitlar for insert with check (true);
create policy "Public update kayitlar" on public.kayitlar for update using (true) with check (true);
create policy "Public delete kayitlar" on public.kayitlar for delete using (true);

drop policy if exists "Public read oring" on public.oring;
drop policy if exists "Public insert oring" on public.oring;
drop policy if exists "Public update oring" on public.oring;
drop policy if exists "Public delete oring" on public.oring;
create policy "Public read oring" on public.oring for select using (true);
create policy "Public insert oring" on public.oring for insert with check (true);
create policy "Public update oring" on public.oring for update using (true) with check (true);
create policy "Public delete oring" on public.oring for delete using (true);

notify pgrst, 'reload schema';

select to_regclass('public.kayitlar') as kayitlar,
       to_regclass('public.oring') as oring;

create table if not exists graphql_public.kayitlar (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists graphql_public.oring (
  id text primary key,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table graphql_public.kayitlar enable row level security;
alter table graphql_public.oring enable row level security;

grant select, insert, update, delete on graphql_public.kayitlar to anon, authenticated;
grant select, insert, update, delete on graphql_public.oring to anon, authenticated;

drop policy if exists "Public read kayitlar" on graphql_public.kayitlar;
drop policy if exists "Public insert kayitlar" on graphql_public.kayitlar;
drop policy if exists "Public update kayitlar" on graphql_public.kayitlar;
drop policy if exists "Public delete kayitlar" on graphql_public.kayitlar;
create policy "Public read kayitlar" on graphql_public.kayitlar for select using (true);
create policy "Public insert kayitlar" on graphql_public.kayitlar for insert with check (true);
create policy "Public update kayitlar" on graphql_public.kayitlar for update using (true) with check (true);
create policy "Public delete kayitlar" on graphql_public.kayitlar for delete using (true);

drop policy if exists "Public read oring" on graphql_public.oring;
drop policy if exists "Public insert oring" on graphql_public.oring;
drop policy if exists "Public update oring" on graphql_public.oring;
drop policy if exists "Public delete oring" on graphql_public.oring;
create policy "Public read oring" on graphql_public.oring for select using (true);
create policy "Public insert oring" on graphql_public.oring for insert with check (true);
create policy "Public update oring" on graphql_public.oring for update using (true) with check (true);
create policy "Public delete oring" on graphql_public.oring for delete using (true);

notify pgrst, 'reload schema';

select to_regclass('graphql_public.kayitlar') as graphql_kayitlar,
       to_regclass('graphql_public.oring') as graphql_oring;
