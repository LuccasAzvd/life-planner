-- Life planner: run this once in Supabase > SQL Editor > New query > Run.
-- It makes one private table for everyone's records.
-- Each person can only see and change their own rows, and only after
-- two-step verification (a code from their authenticator app).

create table if not exists public.records (
  user_id    uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  kind       text        not null check (kind in ('e', 'b', 's')),   -- e = entry, b = book, s = settings
  id         text        not null check (char_length(id) between 1 and 80),
  data       jsonb       not null check (octet_length(data::text) <= 20000),
  updated_at timestamptz not null default now(),
  primary key (user_id, kind, id)
);

alter table public.records enable row level security;

-- Let signed-in people reach the table through the app (no access when signed out).
revoke all on public.records from anon;
grant select, insert, update, delete on public.records to authenticated;

-- Everyone sees and changes only their own rows.
drop policy if exists "Own records: read" on public.records;
drop policy if exists "Own records: add" on public.records;
drop policy if exists "Own records: change" on public.records;
drop policy if exists "Own records: delete" on public.records;
create policy "Own records: read" on public.records for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "Own records: add" on public.records for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "Own records: change" on public.records for update to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "Own records: delete" on public.records for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Nothing is readable or writable without the authenticator code (assurance level aal2).
drop policy if exists "Two-step verification required" on public.records;
create policy "Two-step verification required" on public.records as restrictive to authenticated
  using ((select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.jwt() ->> 'aal') = 'aal2');
