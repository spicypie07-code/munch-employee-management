create table if not exists public.employee_order_performance (
  id uuid primary key default gen_random_uuid(),
  order_number text not null unique,
  employee_id text null references public.employees(employee_id) on update cascade on delete restrict,
  assigned_decorator text not null,
  branch text,
  internal_branch_name text,
  delivery_date date not null,
  subtotal numeric(12,2),
  total numeric(12,2) not null check (total >= 0),
  source_month date not null,
  imported_at timestamptz not null default now(),
  constraint employee_order_performance_source_month_chk check (date_trunc('month', delivery_date)::date = source_month)
);
create index if not exists employee_order_performance_employee_date_idx on public.employee_order_performance(employee_id, delivery_date);
create index if not exists employee_order_performance_month_idx on public.employee_order_performance(source_month);
alter table public.employee_order_performance enable row level security;
drop policy if exists "admin manages employee order performance" on public.employee_order_performance;
create policy "admin manages employee order performance" on public.employee_order_performance for all to authenticated using (public.is_munch_admin()) with check (public.is_munch_admin());
grant select, insert, update, delete on public.employee_order_performance to authenticated;
