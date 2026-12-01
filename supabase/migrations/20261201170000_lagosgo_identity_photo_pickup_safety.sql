-- LagosGo identity, photo exchange and pickup verification foundation.
-- Additive migration only. Apply to an isolated Supabase branch before any shared environment.
-- Photo bytes belong in a private Storage bucket; these tables retain references and audit metadata.

create table if not exists public.identity_verification (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  verification_status text not null default 'not_started'
    check (verification_status in ('not_started','pending','verified','failed','manual_review')),
  provider_name text,
  provider_reference text,
  verified_name_match boolean,
  verified_at timestamptz,
  updated_at timestamptz not null default now()
);

create table if not exists public.driver_daily_appearance (
  id uuid primary key default gen_random_uuid(),
  driver_user_id uuid not null references public.driver_profiles(user_id) on delete cascade,
  photo_object_path text not null,
  submitted_at timestamptz not null default now(),
  verification_status text not null default 'pending'
    check (verification_status in ('pending','approved','rejected','manual_review')),
  reviewed_at timestamptz,
  reviewer_user_id uuid references public.profiles(id),
  expires_at timestamptz not null default (now() + interval '30 days')
);

create unique index if not exists driver_daily_appearance_one_per_lagos_day_uq
  on public.driver_daily_appearance(driver_user_id, ((submitted_at at time zone 'Africa/Lagos')::date));

create index if not exists driver_daily_appearance_current_idx
  on public.driver_daily_appearance(driver_user_id, submitted_at desc);

create table if not exists public.ride_safety_photos (
  id uuid primary key default gen_random_uuid(),
  ride_id uuid not null references public.rides(id) on delete cascade,
  owner_user_id uuid not null references public.profiles(id),
  photo_kind text not null check (photo_kind in ('driver_daily','passenger_after_hours')),
  photo_object_path text not null,
  submitted_at timestamptz not null default now(),
  expires_at timestamptz not null,
  legal_hold boolean not null default false,
  legal_hold_reason text,
  deleted_at timestamptz,
  created_at timestamptz not null default now(),
  check (expires_at > submitted_at),
  check ((legal_hold = false) or (length(trim(coalesce(legal_hold_reason,''))) > 0))
);

create index if not exists ride_safety_photos_expiry_idx
  on public.ride_safety_photos(expires_at) where deleted_at is null and legal_hold = false;
create index if not exists ride_safety_photos_ride_idx on public.ride_safety_photos(ride_id);

alter table public.rides
  add column if not exists pickup_verified_at timestamptz,
  add column if not exists pickup_verified_by uuid references public.profiles(id),
  add column if not exists pickup_verification_attempts integer not null default 0,
  add column if not exists passenger_after_hours_photo_required boolean not null default false;

-- Use the driver's latest approved daily photo for passenger-facing identity display.
create or replace view public.ride_participant_safety_summary
with (security_invoker = true) as
select
  r.id as ride_id,
  r.passenger_user_id,
  r.driver_user_id,
  r.status,
  r.pickup_verified_at,
  r.passenger_after_hours_photo_required,
  (select d.photo_object_path
     from public.driver_daily_appearance d
    where d.driver_user_id = r.driver_user_id
      and d.verification_status = 'approved'
      and d.submitted_at::date = (now() at time zone 'Africa/Lagos')::date
    order by d.submitted_at desc limit 1) as driver_daily_photo_object_path,
  exists (
    select 1 from public.ride_safety_photos p
     where p.ride_id = r.id and p.photo_kind = 'passenger_after_hours'
       and p.deleted_at is null
  ) as passenger_after_hours_photo_submitted
from public.rides r;

-- Require a current approved daily photo before a driver can mark themselves online.
create or replace function public.enforce_daily_driver_photo_before_online()
returns trigger
language plpgsql security definer set search_path = ''
as $
begin
  if new.is_online = true and (old.is_online = false or old.is_online is null) then
    if not exists (
      select 1 from public.driver_daily_appearance d
      where d.driver_user_id = new.user_id
        and d.verification_status = 'approved'
        and (d.submitted_at at time zone 'Africa/Lagos')::date =
            (now() at time zone 'Africa/Lagos')::date
    ) then
      raise exception 'daily_driver_photo_required' using errcode='42501';
    end if;
  end if;
  return new;
end;
$;

drop trigger if exists driver_daily_photo_required_before_online on public.driver_profiles;
create trigger driver_daily_photo_required_before_online
before update of is_online on public.driver_profiles
for each row execute function public.enforce_daily_driver_photo_before_online();

create or replace function public.lagosgo_driver_daily_photo_ready(p_driver_user_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.driver_daily_appearance d
    where d.driver_user_id = p_driver_user_id
      and d.verification_status = 'approved'
      and (d.submitted_at at time zone 'Africa/Lagos')::date =
          (now() at time zone 'Africa/Lagos')::date
  );
$$;

-- Passenger pickup code is exactly the last four digits of the registered phone number,
-- as instructed. It is trip-bound and only accepted after the assigned driver arrives.
create or replace function public.lagosgo_verify_pickup_code(p_ride_id uuid, p_code text)
returns jsonb
language plpgsql security definer set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_ride public.rides%rowtype;
  v_phone text;
begin
  if v_uid is null then raise exception 'authentication_required' using errcode='28000'; end if;
  if p_code is null or p_code !~ '^[0-9]{4}$' then raise exception 'invalid_pickup_code_format' using errcode='22023'; end if;

  select * into v_ride from public.rides where id = p_ride_id for update;
  if not found then raise exception 'ride_not_found' using errcode='P0002'; end if;
  if v_uid <> v_ride.driver_user_id then raise exception 'assigned_driver_only' using errcode='42501'; end if;
  if v_ride.status not in ('arrived','driver_en_route') then raise exception 'driver_not_at_pickup' using errcode='55000'; end if;
  if v_ride.pickup_verified_at is not null then
    return jsonb_build_object('ok',true,'already_verified',true,'ride_id',p_ride_id);
  end if;
  if v_ride.pickup_verification_attempts >= 5 then raise exception 'pickup_verification_locked' using errcode='42501'; end if;

  select regexp_replace(coalesce(phone,''), '\\D', '', 'g')
    into v_phone from public.profiles where id = v_ride.passenger_user_id;

  update public.rides
     set pickup_verification_attempts = pickup_verification_attempts + 1
   where id = p_ride_id;

  if length(v_phone) < 4 or right(v_phone,4) <> p_code then
    insert into public.ride_events(ride_id,actor_user_id,event_type,details)
      values(p_ride_id,v_uid,'pickup_code_failed',jsonb_build_object('attempt',v_ride.pickup_verification_attempts + 1));
    return jsonb_build_object('ok',false,'error','pickup_code_mismatch','attempts_remaining',greatest(0,4-v_ride.pickup_verification_attempts));
  end if;

  update public.rides
     set pickup_verified_at = now(), pickup_verified_by = v_uid
   where id = p_ride_id;
  insert into public.ride_events(ride_id,actor_user_id,event_type,details)
    values(p_ride_id,v_uid,'pickup_code_verified',jsonb_build_object('method','registered_phone_last_four'));
  return jsonb_build_object('ok',true,'ride_id',p_ride_id,'verified_at',now());
end;
$$;

-- Do not allow trip start until the assigned driver has verified the passenger's pickup code.
create or replace function public.enforce_pickup_verification_before_trip_start()
returns trigger
language plpgsql set search_path = ''
as $
begin
  if new.status = 'in_progress' and old.status is distinct from new.status
     and new.pickup_verified_at is null then
    raise exception 'pickup_verification_required' using errcode='42501';
  end if;
  return new;
end;
$;

drop trigger if exists rides_require_pickup_verification on public.rides;
create trigger rides_require_pickup_verification
before update of status on public.rides
for each row execute function public.enforce_pickup_verification_before_trip_start();

-- Mark whether a passenger image is required based on Lagos local pickup time.
create or replace function public.lagosgo_set_after_hours_photo_requirement(p_ride_id uuid)
returns boolean
language plpgsql security definer set search_path = ''
as $$
declare v_required boolean;
begin
  select ((requested_at at time zone 'Africa/Lagos')::time >= time '20:00')
    into v_required from public.rides where id = p_ride_id;
  if v_required is null then raise exception 'ride_not_found' using errcode='P0002'; end if;
  update public.rides set passenger_after_hours_photo_required = v_required where id = p_ride_id;
  return v_required;
end;
$$;

-- Photo metadata is participant-readable only. Storage bucket must be private and
-- object policies must enforce ride participation; never expose object paths publicly.
alter table public.identity_verification enable row level security;
alter table public.driver_daily_appearance enable row level security;
alter table public.ride_safety_photos enable row level security;

drop policy if exists identity_verification_self_read on public.identity_verification;
create policy identity_verification_self_read on public.identity_verification
  for select to authenticated using (user_id = (select auth.uid()));

drop policy if exists driver_daily_appearance_owner_read on public.driver_daily_appearance;
create policy driver_daily_appearance_owner_read on public.driver_daily_appearance
  for select to authenticated using (
    driver_user_id = (select auth.uid())
    or exists (
      select 1 from public.rides r
      where r.driver_user_id = driver_daily_appearance.driver_user_id
        and r.passenger_user_id = (select auth.uid())
        and r.status in ('accepted','driver_en_route','arrived','in_progress','completed')
    )
  );

drop policy if exists ride_safety_photos_participant_read on public.ride_safety_photos;
create policy ride_safety_photos_participant_read on public.ride_safety_photos
  for select to authenticated using (
    owner_user_id = (select auth.uid())
    or exists (
      select 1 from public.rides r
      where r.id = ride_safety_photos.ride_id
        and (r.passenger_user_id = (select auth.uid()) or r.driver_user_id = (select auth.uid()))
    )
  );

revoke all on public.identity_verification, public.driver_daily_appearance, public.ride_safety_photos from anon, authenticated;
grant select on public.identity_verification, public.driver_daily_appearance, public.ride_safety_photos to authenticated;
grant all on public.identity_verification, public.driver_daily_appearance, public.ride_safety_photos to service_role;
grant execute on function public.lagosgo_verify_pickup_code(uuid,text) to authenticated;
grant execute on function public.lagosgo_driver_daily_photo_ready(uuid) to authenticated;
grant execute on function public.lagosgo_set_after_hours_photo_requirement(uuid) to service_role;

-- Operational deletion worker must delete Storage objects first, then mark deleted_at.
-- It must skip legal_hold=true and must retain audit events after object deletion.
