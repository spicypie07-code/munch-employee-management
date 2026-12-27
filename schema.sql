-- Munch Bakery Employee Management: Supabase schema + privacy-safe public view
-- Apply in Supabase SQL Editor. Configure Auth admin allow-list with the admin email.
create extension if not exists pgcrypto;

create table if not exists public.employees (
  id uuid primary key default gen_random_uuid(),
  employee_id text unique not null,
  name text not null,
  contact_number text,
  nationality text,
  location text not null,
  joining_date date,
  department text not null,
  position text,
  iqama_number text,
  iqama_expiry date,
  baladiya_details text,
  appraisal jsonb not null default '{}'::jsonb,
  employment_status text not null default 'Active',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.dashboard_privacy (
  id boolean primary key default true check (id),
  hide_all_sensitive boolean not null default true,
  show_contact_to_viewers boolean not null default false,
  show_iqama_to_viewers boolean not null default false,
  updated_at timestamptz not null default now()
);
insert into public.dashboard_privacy(id) values(true) on conflict(id) do nothing;

create table if not exists public.locations (
  id uuid primary key default gen_random_uuid(),
  name text unique not null
);
insert into public.locations(name) values ('Jeddah Factory'),('Riyadh Factory'),('Madina') on conflict do nothing;

create table if not exists public.departments (
  id uuid primary key default gen_random_uuid(),
  name text unique not null
);
insert into public.departments(name) values ('Occasion Cake'),('Character Cake'),('Other orders'),('Styro'),('Baker'),('Trainer') on conflict do nothing;

create or replace function public.is_munch_admin()
returns boolean language sql stable security definer set search_path = public, auth
as $$
  select coalesce((auth.jwt() ->> 'email') = 'spicypie07@gmail.com', false);
$$;

alter table public.employees enable row level security;
alter table public.dashboard_privacy enable row level security;
alter table public.locations enable row level security;
alter table public.departments enable row level security;

-- No direct employee-table reads for anon/viewer clients.
revoke all on public.employees from anon, authenticated;
grant select, insert, update, delete on public.employees to authenticated;
create policy "admin manages employees" on public.employees
  for all to authenticated using (public.is_munch_admin()) with check (public.is_munch_admin());

revoke all on public.dashboard_privacy from anon, authenticated;
grant select, insert, update on public.dashboard_privacy to authenticated;
create policy "admin manages privacy" on public.dashboard_privacy
  for all to authenticated using (public.is_munch_admin()) with check (public.is_munch_admin());

revoke all on public.locations, public.departments from anon, authenticated;
grant select, insert, update, delete on public.locations, public.departments to authenticated;
create policy "admin manages locations" on public.locations
  for all to authenticated using (public.is_munch_admin()) with check (public.is_munch_admin());
create policy "admin manages departments" on public.departments
  for all to authenticated using (public.is_munch_admin()) with check (public.is_munch_admin());

-- Public read endpoint. It returns only fields allowed by saved privacy settings.
-- It never returns hidden phone/Iqama columns at all.
create or replace function public.viewer_employees()
returns setof jsonb
language sql stable security definer
set search_path = public
as $$
  select jsonb_strip_nulls(jsonb_build_object(
    'employee_id', e.employee_id,
    'name', e.name,
    'nationality', e.nationality,
    'location', e.location,
    'joining_date', e.joining_date,
    'department', e.department,
    'position', e.position,
    'employment_status', e.employment_status,
    'baladiya_details', e.baladiya_details,
    'contact_number', case when not p.hide_all_sensitive and p.show_contact_to_viewers then e.contact_number else null end,
    'iqama_number', case when not p.hide_all_sensitive and p.show_iqama_to_viewers then e.iqama_number else null end,
    'iqama_expiry', case when not p.hide_all_sensitive and p.show_iqama_to_viewers then e.iqama_expiry else null end
  ))
  from public.employees e
  cross join public.dashboard_privacy p
  where p.id = true
  order by e.location, e.name;
$$;
revoke all on function public.viewer_employees() from public;
grant execute on function public.viewer_employees() to anon, authenticated;

-- Admin-only privacy settings access remains protected by RLS.
