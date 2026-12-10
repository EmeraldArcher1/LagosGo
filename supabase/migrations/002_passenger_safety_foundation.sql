-- LagosGo safety foundation, migration 002
-- Creates a private, auditable safety-case store. This does NOT enable public SOS
-- or create a staffed response desk/route-marshal network.
-- Apply only to the dedicated LagosGo Supabase project after reviewed preview tests.

create extension if not exists pgcrypto;

create table public.safety_cases (
  id uuid primary key default gen_random_uuid(),
  ride_id uuid not null references public.rides(id),
  passenger_user_id uuid not null references public.profiles(id),
  status text not null default 'received'
    check (status in ('received','acknowledged','triaging','partner_requested','public_service_escalation','resolved','closed_false_alarm')),
  severity text not null default 'unassessed'
    check (severity in ('unassessed','urgent','critical')),
  idempotency_key uuid not null,
  initial_latitude double precision,
  initial_longitude double precision,
  initial_accuracy_m double precision,
  location_captured_at timestamptz,
  location_source text not null default 'device_gps'
    check (location_source in ('device_gps','last_known_device_location')),
  location_is_stale boolean not null default false,
  passenger_note text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (passenger_user_id, idempotency_key),
  constraint safety_latitude_range check (initial_latitude is null or initial_latitude between -90 and 90),
  constraint safety_longitude_range check (initial_longitude is null or initial_longitude between -180 and 180),
  constraint safety_accuracy_nonnegative check (initial_accuracy_m is null or initial_accuracy_m >= 0),
  constraint safety_location_pair check (
    (initial_latitude is null and initial_longitude is null)
    or (initial_latitude is not null and initial_longitude is not null)
  )
);

create index safety_cases_created_idx on public.safety_cases (created_at desc);
create index safety_cases_open_idx on public.safety_cases (status, created_at desc)
  where status not in ('resolved','closed_false_alarm');

create table public.safety_case_events (
  id bigint generated always as identity primary key,
  safety_case_id uuid not null references public.safety_cases(id),
  actor_user_id uuid references public.profiles(id),
  actor_type text not null check (actor_type in ('passenger','safety_operator','partner','system')),
  event_type text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index safety_case_events_timeline_idx on public.safety_case_events (safety_case_id, created_at);

create table public.route_safety_partners (
  id uuid primary key default gen_random_uuid(),
  legal_name text not null,
  verified_contact_name text,
  verified_phone text,
  provider_type text not null check (provider_type in ('licensed_security','roadside_assistance','other_approved')),
  verification_status text not null default 'pending'
    check (verification_status in ('pending','verified','suspended','expired')),
  training_valid_until timestamptz,
  insurance_valid_until timestamptz,
  coverage_description text,
  operating_hours jsonb not null default '{}'::jsonb,
  is_on_duty boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.safety_case_assignments (
  id uuid primary key default gen_random_uuid(),
  safety_case_id uuid not null references public.safety_cases(id),
  partner_id uuid not null references public.route_safety_partners(id),
  assigned_by uuid references public.profiles(id),
  status text not null default 'offered'
    check (status in ('offered','acknowledged','declined','en_route','arrived','cancelled','completed')),
  offered_at timestamptz not null default now(),
  acknowledged_at timestamptz,
  arrived_at timestamptz,
  completed_at timestamptz,
  operator_notes text
);
create index safety_assignments_case_idx on public.safety_case_assignments (safety_case_id, offered_at desc);

-- Raw passenger safety data is not directly readable or writable by browser clients.
alter table public.safety_cases enable row level security;
alter table public.safety_case_events enable row level security;
alter table public.route_safety_partners enable row level security;
alter table public.safety_case_assignments enable row level security;

-- No client-facing policies are intentionally created. Server-side service-role
-- handlers and approved operator tooling are the only access path.
revoke all on public.safety_cases from anon, authenticated;
revoke all on public.safety_case_events from anon, authenticated;
revoke all on public.route_safety_partners from anon, authenticated;
revoke all on public.safety_case_assignments from anon, authenticated;

create or replace function public.lagosgo_create_passenger_sos(
  p_ride_id uuid,
  p_idempotency_key uuid,
  p_latitude double precision default null,
  p_longitude double precision default null,
  p_accuracy_m double precision default null,
  p_location_captured_at timestamptz default null,
  p_location_source text default 'device_gps',
  p_location_is_stale boolean default false
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id uuid := auth.uid();
  v_role public.lagosgo_user_role;
  v_ride public.rides%rowtype;
  v_case_id uuid;
begin
  if v_user_id is null then
    raise exception 'authentication_required' using errcode = '28000';
  end if;

  select role into v_role
  from public.profiles
  where id = v_user_id;

  if v_role is distinct from 'passenger'::public.lagosgo_user_role then
    raise exception 'passenger_account_required' using errcode = '42501';
  end if;

  select * into v_ride
  from public.rides
  where id = p_ride_id
    and passenger_user_id = v_user_id
  for share;

  if not found then
    raise exception 'ride_not_found_or_not_owned' using errcode = '42501';
  end if;

  if v_ride.status not in ('accepted','driver_en_route','arrived','in_progress') then
    raise exception 'sos_requires_active_ride' using errcode = '22023';
  end if;

  if p_idempotency_key is null then
    raise exception 'idempotency_key_required' using errcode = '22023';
  end if;

  if (p_latitude is null) <> (p_longitude is null)
     or (p_latitude is not null and (p_latitude < -90 or p_latitude > 90))
     or (p_longitude is not null and (p_longitude < -180 or p_longitude > 180))
     or (p_accuracy_m is not null and p_accuracy_m < 0) then
    raise exception 'invalid_location_payload' using errcode = '22023';
  end if;

  if p_location_source not in ('device_gps','last_known_device_location') then
    raise exception 'invalid_location_source' using errcode = '22023';
  end if;

  insert into public.safety_cases (
    ride_id, passenger_user_id, idempotency_key,
    initial_latitude, initial_longitude, initial_accuracy_m,
    location_captured_at, location_source, location_is_stale
  ) values (
    p_ride_id, v_user_id, p_idempotency_key,
    p_latitude, p_longitude, p_accuracy_m,
    p_location_captured_at, p_location_source, coalesce(p_location_is_stale, false)
  )
  on conflict (passenger_user_id, idempotency_key) do nothing
  returning id into v_case_id;

  if v_case_id is null then
    select id into v_case_id
    from public.safety_cases
    where passenger_user_id = v_user_id
      and idempotency_key = p_idempotency_key;
  else
    insert into public.safety_case_events (
      safety_case_id, actor_user_id, actor_type, event_type, details
    ) values (
      v_case_id, v_user_id, 'passenger', 'passenger_sos_received',
      jsonb_build_object('location_available', p_latitude is not null,
                         'location_source', p_location_source,
                         'location_is_stale', coalesce(p_location_is_stale, false))
    );
  end if;

  return v_case_id;
end;
$$;

revoke all on function public.lagosgo_create_passenger_sos(uuid, uuid, double precision, double precision, double precision, timestamptz, text, boolean) from public, anon;
grant execute on function public.lagosgo_create_passenger_sos(uuid, uuid, double precision, double precision, double precision, timestamptz, text, boolean) to authenticated;

comment on table public.safety_cases is
  'Highly restricted passenger emergency cases. Public SOS must remain disabled until human safety operations and legal/privacy gates are complete.';
comment on table public.route_safety_partners is
  'Restricted registry of vetted route-response providers; not a public marshal directory.';
