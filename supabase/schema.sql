-- Radio RN: catálogo de rádios e revisão para o app.
-- Prefixo radio_ porque o banco é compartilhado com outros projetos.
-- Já aplicado no Supabase (migrations radio_catalog_schema e radio_revoke_trigger_function_execute).

create table public.radio_catalog_meta (
  id integer primary key default 1,
  revision bigint not null default 1,
  updated_at timestamptz not null default now(),
  constraint radio_catalog_meta_single_row check (id = 1),
  constraint radio_catalog_meta_revision_positive check (revision >= 1)
);

comment on table public.radio_catalog_meta is
  'Revisão do catálogo Radio RN. O app consulta este número ao abrir e só baixa a lista se mudou.';

insert into public.radio_catalog_meta (id, revision)
values (1, 1);

create table public.radio_stations (
  id uuid primary key default gen_random_uuid(),
  slug text not null,
  name text not null,
  city text not null,
  frequency text,
  band text,
  stream_url text not null,
  stream_url_backup text,
  website_url text,
  logo_url text,
  genre text,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint radio_stations_slug_unique unique (slug),
  constraint radio_stations_slug_format check (slug ~ '^[a-z0-9]+(?:-[a-z0-9]+)*$'),
  constraint radio_stations_name_not_blank check (length(trim(name)) > 0),
  constraint radio_stations_city_not_blank check (length(trim(city)) > 0),
  constraint radio_stations_stream_url_not_blank check (length(trim(stream_url)) > 0),
  constraint radio_stations_band_allowed check (band is null or band in ('FM', 'AM', 'WEB'))
);

comment on table public.radio_stations is
  'Rádios do Rio Grande do Norte. is_active = false remove a emissora do app na próxima sincronização.';

create index radio_stations_active_sort_idx
  on public.radio_stations (is_active, sort_order, name);

create index radio_stations_city_idx
  on public.radio_stations (city);

create or replace function public.radio_set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger radio_stations_set_updated_at
before update on public.radio_stations
for each row
execute function public.radio_set_updated_at();

create or replace function public.radio_bump_catalog_revision()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  update public.radio_catalog_meta
  set
    revision = revision + 1,
    updated_at = now()
  where id = 1;
  return null;
end;
$$;

create trigger radio_stations_bump_revision
after insert or update or delete on public.radio_stations
for each statement
execute function public.radio_bump_catalog_revision();

create or replace function public.radio_get_catalog_revision()
returns bigint
language sql
stable
security invoker
set search_path = public
as $$
  select revision
  from public.radio_catalog_meta
  where id = 1;
$$;

comment on function public.radio_get_catalog_revision() is
  'Retorna a revisão atual do catálogo Radio RN. Chamada pelo app ao abrir.';

revoke all on function public.radio_get_catalog_revision() from public;
grant execute on function public.radio_get_catalog_revision() to anon, authenticated;
revoke all on function public.radio_set_updated_at() from public, anon, authenticated;
revoke all on function public.radio_bump_catalog_revision() from public, anon, authenticated;

alter table public.radio_catalog_meta enable row level security;
alter table public.radio_stations enable row level security;

revoke all on table public.radio_catalog_meta from anon, authenticated;
revoke all on table public.radio_stations from anon, authenticated;
grant select on table public.radio_catalog_meta to anon, authenticated;
grant select on table public.radio_stations to anon, authenticated;

create policy radio_catalog_meta_select
on public.radio_catalog_meta
for select
to anon, authenticated
using (true);

create policy radio_stations_select_active
on public.radio_stations
for select
to anon, authenticated
using (is_active = true);
