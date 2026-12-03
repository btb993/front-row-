-- Front Row: shared lists (you and friends edit the same list). Run once in the Supabase SQL editor. Safe to run again.
create table if not exists public.fr_shared (
  id uuid primary key default gen_random_uuid(),
  owner uuid not null default auth.uid() references auth.users(id) on delete cascade,
  members uuid[] not null default '{}',
  data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now());
alter table public.fr_shared enable row level security;
drop policy if exists "fr_shared read" on public.fr_shared;
drop policy if exists "fr_shared add" on public.fr_shared;
drop policy if exists "fr_shared change" on public.fr_shared;
drop policy if exists "fr_shared remove" on public.fr_shared;
create policy "fr_shared read" on public.fr_shared for select to authenticated using (auth.uid() = owner or auth.uid() = any(members));
create policy "fr_shared add" on public.fr_shared for insert to authenticated with check (owner = auth.uid());
create policy "fr_shared change" on public.fr_shared for update to authenticated using (auth.uid() = owner or auth.uid() = any(members)) with check (auth.uid() = owner or auth.uid() = any(members));
create policy "fr_shared remove" on public.fr_shared for delete to authenticated using (owner = auth.uid());
