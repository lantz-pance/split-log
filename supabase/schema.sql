-- Split log: database setup. Paste this whole file into Supabase > SQL Editor > New query, then press Run.
-- The table is locked: nobody can read or write it directly. The app talks to it only through
-- the two functions below, and both require the group code.

create table if not exists public.docs (
  group_code text not null,
  path       text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (group_code, path)
);
create index if not exists docs_sync on public.docs (group_code, updated_at);
alter table public.docs enable row level security;   -- no policies = no direct access

create or replace function public.get_docs(code text, since timestamptz default null)
returns table(path text, data jsonb, updated_at timestamptz)
language sql security definer set search_path = public as $$
  select d.path, d.data, d.updated_at
  from public.docs d
  where d.group_code = code and length(code) >= 8
    and (since is null or d.updated_at >= since)
  order by d.updated_at
  limit 1000;
$$;

create or replace function public.put_docs(code text, rows jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if length(code) < 8 then raise exception 'group code too short'; end if;
  if jsonb_typeof(rows) <> 'array' or jsonb_array_length(rows) > 200 then raise exception 'bad rows'; end if;
  if exists (select 1 from jsonb_array_elements(rows) r where (r->>'path') !~ '^people/[a-z0-9-]{1,40}(/(sessions|dailies)/[0-9a-z_-]{1,40})?$' or r->'data' is null) then
    raise exception 'bad path';
  end if;
  insert into public.docs (group_code, path, data, updated_at)
  select code, r->>'path', r->'data', now() from jsonb_array_elements(rows) r
  on conflict (group_code, path) do update set data = excluded.data, updated_at = now();
end;
$$;

revoke all on function public.get_docs(text, timestamptz) from public;
revoke all on function public.put_docs(text, jsonb) from public;
grant execute on function public.get_docs(text, timestamptz) to anon, authenticated;
grant execute on function public.put_docs(text, jsonb) to anon, authenticated;
