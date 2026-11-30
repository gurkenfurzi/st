-- Run in Supabase SQL Editor. Single school per project.
begin;
create table if not exists public.studia_profiles (user_id uuid primary key references auth.users(id) on delete cascade,role text not null check(role in ('admin','student','teacher')),entity_id text not null default '',check(role='admin' or length(entity_id)>0));
create table if not exists public.studia_state (id integer primary key check(id=1),revision bigint not null default 0,document jsonb not null default '{}'::jsonb);
insert into public.studia_state(id) values(1) on conflict do nothing;
create table if not exists public.studia_feeds (role text not null check(role in ('student','teacher')),entity_id text not null,revision bigint not null,document jsonb not null,primary key(role,entity_id));
create table if not exists public.studia_notes (user_id uuid primary key references auth.users(id) on delete cascade,notes jsonb not null default '[]'::jsonb check(jsonb_typeof(notes)='array'));
alter table public.studia_profiles enable row level security;
alter table public.studia_state enable row level security;
alter table public.studia_feeds enable row level security;
alter table public.studia_notes enable row level security;
revoke all on public.studia_profiles,public.studia_state,public.studia_feeds,public.studia_notes from public,anon,authenticated;
grant select on public.studia_profiles,public.studia_state,public.studia_feeds to authenticated;
grant select,insert,update on public.studia_notes to authenticated;
drop policy if exists profile_self on public.studia_profiles;
create policy profile_self on public.studia_profiles for select to authenticated using(user_id=(select auth.uid()));
drop policy if exists state_admin on public.studia_state;
create policy state_admin on public.studia_state for select to authenticated using(exists(select 1 from public.studia_profiles p where p.user_id=(select auth.uid()) and p.role='admin'));
drop policy if exists feed_own on public.studia_feeds;
create policy feed_own on public.studia_feeds for select to authenticated using(exists(select 1 from public.studia_profiles p where p.user_id=(select auth.uid()) and p.role=studia_feeds.role and p.entity_id=studia_feeds.entity_id));
drop policy if exists notes_own on public.studia_notes;
create policy notes_own on public.studia_notes for all to authenticated using(user_id=(select auth.uid()) and exists(select 1 from public.studia_profiles p where p.user_id=(select auth.uid()))) with check(user_id=(select auth.uid()) and exists(select 1 from public.studia_profiles p where p.user_id=(select auth.uid())));
create or replace function public.studia_commit(expected bigint,doc jsonb,feeds jsonb default null) returns bigint language plpgsql security definer set search_path='' as $$
declare next_rev bigint; item jsonb;
begin
 if not exists(select 1 from public.studia_profiles where user_id=auth.uid() and role='admin') then raise exception 'Keine Verwaltungsberechtigung' using errcode='42501'; end if;
 if jsonb_typeof(doc) is distinct from 'object' or doc->>'version' is distinct from '1' then raise exception 'Ungueltiges Dokument'; end if;
 update public.studia_state set document=doc - 'notes',revision=revision+1 where id=1 and revision=expected returning revision into next_rev;
 if not found then raise exception 'Stand veraltet. Online synchronisieren und erneut bearbeiten.'; end if;
 if feeds is not null then
  if jsonb_typeof(feeds) is distinct from 'array' then raise exception 'Ungueltige Feeds'; end if;
  delete from public.studia_feeds;
  for item in select value from jsonb_array_elements(feeds) loop
   insert into public.studia_feeds(role,entity_id,revision,document) values(item->>'role',item->>'entity_id',next_rev,(item->'document')-'notes');
  end loop;
 end if;
 return next_rev;
end; $$;
revoke all on function public.studia_commit(bigint,jsonb,jsonb) from public,anon,authenticated;
grant execute on function public.studia_commit(bigint,jsonb,jsonb) to authenticated;
commit;
-- Create users in Authentication > Users. Replace UUID placeholders with real IDs.
-- insert into public.studia_profiles(user_id,role,entity_id) values ('ADMIN-UUID','admin','');
-- insert into public.studia_profiles(user_id,role,entity_id) values ('STUDENT-UUID','student','c0');
-- insert into public.studia_profiles(user_id,role,entity_id) values ('TEACHER-UUID','teacher','t0');
