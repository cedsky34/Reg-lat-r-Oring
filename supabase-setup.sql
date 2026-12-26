create table if not exists public.kayitlar (
  id text primary key,
  owner_id uuid references auth.users(id) on delete set null,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.oring (
  id text primary key,
  owner_id uuid references auth.users(id) on delete set null,
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.kayitlar
  add column if not exists owner_id uuid references auth.users(id) on delete set null;
alter table public.oring
  add column if not exists owner_id uuid references auth.users(id) on delete set null;

create table if not exists public.user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin', 'user')) default 'user',
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user_role()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.user_roles(user_id, role)
  values (new.id, 'user')
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists create_role_for_new_auth_user on auth.users;
create trigger create_role_for_new_auth_user
  after insert on auth.users
  for each row execute procedure public.handle_new_user_role();

alter table public.kayitlar enable row level security;
alter table public.oring enable row level security;
alter table public.user_roles enable row level security;

revoke all on public.kayitlar, public.oring, public.user_roles from public, anon, authenticated;
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.kayitlar, public.oring to authenticated;
grant select on public.user_roles to authenticated;

create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.user_roles
    where user_id = auth.uid() and role = 'admin'
  );
$$;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

drop policy if exists "Public read kayitlar" on public.kayitlar;
drop policy if exists "Public insert kayitlar" on public.kayitlar;
drop policy if exists "Public update kayitlar" on public.kayitlar;
drop policy if exists "Public delete kayitlar" on public.kayitlar;
drop policy if exists "Authenticated read kayitlar" on public.kayitlar;
drop policy if exists "Owner insert kayitlar" on public.kayitlar;
drop policy if exists "Owner update kayitlar" on public.kayitlar;
drop policy if exists "Admin delete kayitlar" on public.kayitlar;
create policy "Authenticated read kayitlar"
  on public.kayitlar for select to authenticated using (true);
create policy "Owner insert kayitlar"
  on public.kayitlar for insert to authenticated with check (owner_id = auth.uid());
create policy "Owner update kayitlar"
  on public.kayitlar for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Admin delete kayitlar"
  on public.kayitlar for delete to authenticated using (public.is_admin());

drop policy if exists "Public read oring" on public.oring;
drop policy if exists "Public insert oring" on public.oring;
drop policy if exists "Public update oring" on public.oring;
drop policy if exists "Public delete oring" on public.oring;
drop policy if exists "Authenticated read oring" on public.oring;
drop policy if exists "Owner insert oring" on public.oring;
drop policy if exists "Owner update oring" on public.oring;
drop policy if exists "Admin delete oring" on public.oring;
create policy "Authenticated read oring"
  on public.oring for select to authenticated using (true);
create policy "Owner insert oring"
  on public.oring for insert to authenticated with check (owner_id = auth.uid());
create policy "Owner update oring"
  on public.oring for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy "Admin delete oring"
  on public.oring for delete to authenticated using (public.is_admin());

drop policy if exists "Read own role" on public.user_roles;
create policy "Read own role"
  on public.user_roles for select to authenticated using (user_id = auth.uid());

notify pgrst, 'reload schema';

select to_regclass('public.kayitlar') as kayitlar,
       to_regclass('public.oring') as oring,
       to_regclass('public.user_roles') as user_roles;
