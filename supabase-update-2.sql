-- Life planner, update 2: share Calendar, Highlights and Social events with one other account.
-- Run once in Supabase > SQL Editor > New query > Run. It is safe to run again.

-- 1. Records can be marked as shared.
alter table public.records add column if not exists shared boolean not null default false;

-- 2. Invitations between two accounts.
create table if not exists public.links (
  id         uuid        primary key default gen_random_uuid(),
  from_user  uuid        not null default auth.uid() references auth.users (id) on delete cascade,
  from_email text        not null,
  to_email   text        not null check (to_email = lower(to_email) and char_length(to_email) between 3 and 200),
  to_user    uuid        references auth.users (id) on delete cascade,
  status     text        not null default 'pending' check (status in ('pending', 'accepted')),
  created_at timestamptz not null default now()
);
create unique index if not exists links_once on public.links (from_user, to_email);
alter table public.links enable row level security;
revoke all on public.links from anon;
grant select, insert, delete on public.links to authenticated;

drop policy if exists "Links: see mine" on public.links;
create policy "Links: see mine" on public.links for select to authenticated
  using (from_user = (select auth.uid()) or to_user = (select auth.uid()) or to_email = lower((select auth.jwt() ->> 'email')));
drop policy if exists "Links: invite" on public.links;
create policy "Links: invite" on public.links for insert to authenticated
  with check (from_user = (select auth.uid()) and from_email = lower((select auth.jwt() ->> 'email'))
              and status = 'pending' and to_user is null and to_email <> from_email);
drop policy if exists "Links: remove" on public.links;
create policy "Links: remove" on public.links for delete to authenticated
  using (from_user = (select auth.uid()) or to_user = (select auth.uid()) or to_email = lower((select auth.jwt() ->> 'email')));
drop policy if exists "Links: two-step" on public.links;
create policy "Links: two-step" on public.links as restrictive to authenticated
  using ((select auth.jwt() ->> 'aal') = 'aal2') with check ((select auth.jwt() ->> 'aal') = 'aal2');

-- 3. Helper checks, kept out of the public API.
create schema if not exists private;
create or replace function private.is_linked(a uuid, b uuid) returns boolean
  language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.links l
                 where l.status = 'accepted'
                   and ((l.from_user = a and l.to_user = b) or (l.from_user = b and l.to_user = a)));
$$;
revoke all on function private.is_linked(uuid, uuid) from public;
grant usage on schema private to authenticated;
grant execute on function private.is_linked(uuid, uuid) to authenticated;

-- 4. Accepting an invite (only the invited email, only with the authenticator code).
create or replace function public.accept_link(link uuid) returns void
  language plpgsql security definer set search_path = ''
as $$
begin
  if coalesce(auth.jwt() ->> 'aal', '') <> 'aal2' then
    raise exception 'two-step verification required';
  end if;
  update public.links set to_user = auth.uid(), status = 'accepted'
   where id = link and status = 'pending'
     and to_email = lower(auth.jwt() ->> 'email') and from_user <> auth.uid();
  if not found then
    raise exception 'invite not found';
  end if;
end;
$$;
revoke all on function public.accept_link(uuid) from public, anon;
grant execute on function public.accept_link(uuid) to authenticated;

-- 5. Records: your own rows, plus rows a linked person marked as shared (they can be edited by both).
drop policy if exists "Own records: read" on public.records;
drop policy if exists "Own records: add" on public.records;
drop policy if exists "Own records: change" on public.records;
drop policy if exists "Own records: delete" on public.records;
drop policy if exists "Records: read" on public.records;
drop policy if exists "Records: add" on public.records;
drop policy if exists "Records: change" on public.records;
drop policy if exists "Records: delete" on public.records;
create policy "Records: read" on public.records for select to authenticated
  using (user_id = (select auth.uid()) or (shared and private.is_linked(user_id, (select auth.uid()))));
create policy "Records: add" on public.records for insert to authenticated
  with check (user_id = (select auth.uid()));
create policy "Records: change" on public.records for update to authenticated
  using (user_id = (select auth.uid()) or (shared and private.is_linked(user_id, (select auth.uid()))))
  with check (user_id = (select auth.uid()) or (shared and private.is_linked(user_id, (select auth.uid()))));
create policy "Records: delete" on public.records for delete to authenticated
  using (user_id = (select auth.uid()) or (shared and private.is_linked(user_id, (select auth.uid()))));
-- The "Two-step verification required" rule from the first setup stays in place.
