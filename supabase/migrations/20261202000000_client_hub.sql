begin;

create table public.coaches (
  id bigint generated always as identity primary key,
  name text not null
);
create table public.clients (
  id bigint generated always as identity primary key,
  airtable_record_id text unique,
  name text not null,
  coach_id bigint references public.coaches
);
create table public.check_ins (
  id bigint generated always as identity primary key,
  airtable_record_id text unique,
  client_id bigint not null references public.clients,
  check_in_date date not null,
  notes text not null check (char_length(notes) <= 1000)
);
create index on public.check_ins (client_id, check_in_date desc, id desc);

alter table public.coaches enable row level security;
alter table public.clients enable row level security;
alter table public.check_ins enable row level security;

revoke all on public.coaches, public.clients, public.check_ins from anon, authenticated;
grant select on public.coaches, public.clients, public.check_ins to authenticated;
grant update (coach_id) on public.clients to authenticated;
grant insert (client_id, check_in_date, notes) on public.check_ins to authenticated;

create policy demo_coaches on public.coaches for select to authenticated
  using (auth.jwt()->'app_metadata'->>'hub_demo' = 'true');
create policy demo_clients on public.clients for all to authenticated
  using (auth.jwt()->'app_metadata'->>'hub_demo' = 'true')
  with check (auth.jwt()->'app_metadata'->>'hub_demo' = 'true');
create policy demo_check_ins on public.check_ins for all to authenticated
  using (auth.jwt()->'app_metadata'->>'hub_demo' = 'true')
  with check (auth.jwt()->'app_metadata'->>'hub_demo' = 'true');

create view public.client_summary with (security_invoker = true) as
select c.id, c.name, c.coach_id, coach.name as coach_name,
       totals.check_in_count, totals.check_in_dates, latest.notes as last_check_in_notes
from public.clients c
left join public.coaches coach on coach.id = c.coach_id
cross join lateral (
  select count(*) as check_in_count,
         array_agg(i.check_in_date order by i.check_in_date desc, i.id desc) as check_in_dates
  from public.check_ins i where i.client_id = c.id
) totals
left join lateral (
  select i.notes from public.check_ins i where i.client_id = c.id
  order by i.check_in_date desc, i.id desc limit 1
) latest on true;

revoke all on public.client_summary from anon, authenticated;
grant select on public.client_summary to authenticated;

with demo_coach as (
  insert into public.coaches (name) values ('Morgan Lee') returning id
), demo_client as (
  insert into public.clients (name, coach_id)
  select 'Alex Rivera', id from demo_coach returning id
)
insert into public.check_ins (client_id, check_in_date, notes)
select id, current_date - 7, 'Completed three planned sessions.' from demo_client;

insert into public.coaches (name) values ('Jordan Parker');
insert into public.clients (name) values ('Casey Brooks');

commit;
