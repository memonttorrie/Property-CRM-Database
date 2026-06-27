-- =====================================================================
-- PARCEL — Property Intelligence CRM
-- Full Supabase schema: tables, security, triggers, indexes
-- Run this entire file once in the Supabase SQL Editor (Database > SQL Editor > New query)
-- Safe to re-run: most statements use IF NOT EXISTS / OR REPLACE
-- =====================================================================

create extension if not exists pgcrypto;

-- =====================================================================
-- 1. TABLES
-- =====================================================================

-- Extends auth.users with app-level profile/role data
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  role text not null default 'agent' check (role in ('admin','agent')),
  phone text,
  avatar_url text,
  commission_rate numeric(5,2) not null default 3.00,
  monthly_target numeric(14,2) not null default 0,
  status text not null default 'active' check (status in ('active','inactive')),
  created_at timestamptz not null default now()
);

-- Reference / market data per city
create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country text not null default '',
  region text,
  avg_price_per_sqm numeric(14,2) not null default 0,
  market_trend text not null default 'stable' check (market_trend in ('rising','stable','declining')),
  growth_rate numeric(6,2) not null default 0,
  population integer,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  email text,
  phone text,
  client_type text not null default 'buyer' check (client_type in ('buyer','seller','investor','tenant')),
  budget_min numeric(14,2),
  budget_max numeric(14,2),
  preferred_city_id uuid references public.cities(id) on delete set null,
  status text not null default 'lead' check (status in ('lead','active','closed','inactive')),
  source text not null default 'other' check (source in ('referral','website','social_media','walk_in','advertisement','other')),
  assigned_agent_id uuid references public.profiles(id) on delete set null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  address text,
  city_id uuid references public.cities(id) on delete set null,
  property_type text not null default 'apartment' check (property_type in ('apartment','villa','house','office','retail','land','warehouse')),
  listing_type text not null default 'sale' check (listing_type in ('sale','rent')),
  status text not null default 'available' check (status in ('available','reserved','sold','rented','off_market')),
  price numeric(14,2) not null default 0,
  purchase_price numeric(14,2),
  size_sqm numeric(10,2),
  bedrooms integer,
  bathrooms integer,
  agent_id uuid references public.profiles(id) on delete set null,
  listing_date date not null default current_date,
  sold_date date,
  image_url text,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  client_id uuid references public.clients(id) on delete cascade,
  property_id uuid references public.properties(id) on delete set null,
  agent_id uuid references public.profiles(id) on delete set null,
  stage text not null default 'new' check (stage in ('new','contacted','qualified','negotiation','won','lost')),
  source text not null default 'other',
  estimated_value numeric(14,2) not null default 0,
  probability integer not null default 20 check (probability between 0 and 100),
  expected_close_date date,
  lost_reason text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.deals (
  id uuid primary key default gen_random_uuid(),
  lead_id uuid references public.leads(id) on delete set null,
  client_id uuid references public.clients(id) on delete set null,
  property_id uuid references public.properties(id) on delete set null,
  agent_id uuid references public.profiles(id) on delete set null,
  deal_type text not null default 'sale' check (deal_type in ('sale','rent','lease')),
  status text not null default 'target' check (status in ('target','in_progress','closed_won','closed_lost')),
  deal_value numeric(14,2) not null default 0,
  commission_rate numeric(5,2) not null default 3.00,
  commission_amount numeric(14,2) not null default 0,
  target_date date,
  closed_date date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.investments (
  id uuid primary key default gen_random_uuid(),
  property_id uuid references public.properties(id) on delete set null,
  investor_client_id uuid references public.clients(id) on delete set null,
  investment_type text not null default 'purchase' check (investment_type in ('purchase','renovation','flip','rental_hold','development')),
  amount_invested numeric(14,2) not null default 0,
  expected_roi_percent numeric(6,2) not null default 0,
  actual_roi_percent numeric(6,2),
  current_value numeric(14,2),
  investment_date date not null default current_date,
  exit_date date,
  status text not null default 'active' check (status in ('active','exited')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.financial_transactions (
  id uuid primary key default gen_random_uuid(),
  transaction_type text not null check (transaction_type in ('income','expense','commission','maintenance','tax','other')),
  category text,
  amount numeric(14,2) not null,
  currency text not null default 'USD',
  transaction_date date not null default current_date,
  city_id uuid references public.cities(id) on delete set null,
  property_id uuid references public.properties(id) on delete set null,
  deal_id uuid references public.deals(id) on delete set null,
  investment_id uuid references public.investments(id) on delete set null,
  description text,
  created_at timestamptz not null default now()
);

-- =====================================================================
-- 2. INDEXES
-- =====================================================================

create index if not exists idx_clients_agent on public.clients(assigned_agent_id);
create index if not exists idx_clients_city on public.clients(preferred_city_id);
create index if not exists idx_properties_city on public.properties(city_id);
create index if not exists idx_properties_agent on public.properties(agent_id);
create index if not exists idx_leads_agent on public.leads(agent_id);
create index if not exists idx_leads_client on public.leads(client_id);
create index if not exists idx_leads_property on public.leads(property_id);
create index if not exists idx_deals_agent on public.deals(agent_id);
create index if not exists idx_deals_property on public.deals(property_id);
create index if not exists idx_deals_client on public.deals(client_id);
create index if not exists idx_investments_property on public.investments(property_id);
create index if not exists idx_financial_property on public.financial_transactions(property_id);
create index if not exists idx_financial_deal on public.financial_transactions(deal_id);
create index if not exists idx_financial_city on public.financial_transactions(city_id);
create index if not exists idx_financial_date on public.financial_transactions(transaction_date);

-- =====================================================================
-- 3. FUNCTIONS & TRIGGERS
-- =====================================================================

-- Auto-create a profile row whenever someone signs up via Supabase Auth.
-- Role always starts as 'agent' — promote the first admin manually (see bottom of file).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email,
    'agent'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Generic updated_at stamper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_clients_updated_at on public.clients;
create trigger trg_clients_updated_at before update on public.clients
  for each row execute function public.set_updated_at();

drop trigger if exists trg_properties_updated_at on public.properties;
create trigger trg_properties_updated_at before update on public.properties
  for each row execute function public.set_updated_at();

drop trigger if exists trg_leads_updated_at on public.leads;
create trigger trg_leads_updated_at before update on public.leads
  for each row execute function public.set_updated_at();

drop trigger if exists trg_deals_updated_at on public.deals;
create trigger trg_deals_updated_at before update on public.deals
  for each row execute function public.set_updated_at();

-- Helper used inside RLS policies: is the current logged-in user an admin?
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  );
$$;

-- =====================================================================
-- 4. ROW LEVEL SECURITY
-- Model: admins see/manage everything. Agents see everything needed for
-- market insight (read), but can only create/edit records assigned to them.
-- =====================================================================

alter table public.profiles enable row level security;
alter table public.cities enable row level security;
alter table public.clients enable row level security;
alter table public.properties enable row level security;
alter table public.leads enable row level security;
alter table public.deals enable row level security;
alter table public.investments enable row level security;
alter table public.financial_transactions enable row level security;

-- profiles
drop policy if exists "profiles_select_all" on public.profiles;
create policy "profiles_select_all" on public.profiles for select using (auth.uid() is not null);

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin" on public.profiles for update
  using (auth.uid() = id or public.is_admin());

drop policy if exists "profiles_delete_admin_only" on public.profiles;
create policy "profiles_delete_admin_only" on public.profiles for delete
  using (public.is_admin());

-- cities
drop policy if exists "cities_select_all" on public.cities;
create policy "cities_select_all" on public.cities for select using (auth.uid() is not null);

drop policy if exists "cities_insert_admin" on public.cities;
create policy "cities_insert_admin" on public.cities for insert with check (public.is_admin());

drop policy if exists "cities_update_admin" on public.cities;
create policy "cities_update_admin" on public.cities for update using (public.is_admin());

drop policy if exists "cities_delete_admin" on public.cities;
create policy "cities_delete_admin" on public.cities for delete using (public.is_admin());

-- clients
drop policy if exists "clients_select" on public.clients;
create policy "clients_select" on public.clients for select
  using (public.is_admin() or assigned_agent_id = auth.uid() or assigned_agent_id is null);

drop policy if exists "clients_insert" on public.clients;
create policy "clients_insert" on public.clients for insert with check (auth.uid() is not null);

drop policy if exists "clients_update" on public.clients;
create policy "clients_update" on public.clients for update
  using (public.is_admin() or assigned_agent_id = auth.uid());

drop policy if exists "clients_delete" on public.clients;
create policy "clients_delete" on public.clients for delete using (public.is_admin());

-- properties
drop policy if exists "properties_select_all" on public.properties;
create policy "properties_select_all" on public.properties for select using (auth.uid() is not null);

drop policy if exists "properties_insert" on public.properties;
create policy "properties_insert" on public.properties for insert with check (auth.uid() is not null);

drop policy if exists "properties_update" on public.properties;
create policy "properties_update" on public.properties for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "properties_delete" on public.properties;
create policy "properties_delete" on public.properties for delete
  using (public.is_admin() or agent_id = auth.uid());

-- leads
drop policy if exists "leads_select" on public.leads;
create policy "leads_select" on public.leads for select
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "leads_insert" on public.leads;
create policy "leads_insert" on public.leads for insert with check (auth.uid() is not null);

drop policy if exists "leads_update" on public.leads;
create policy "leads_update" on public.leads for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "leads_delete" on public.leads;
create policy "leads_delete" on public.leads for delete
  using (public.is_admin() or agent_id = auth.uid());

-- deals
drop policy if exists "deals_select" on public.deals;
create policy "deals_select" on public.deals for select
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "deals_insert" on public.deals;
create policy "deals_insert" on public.deals for insert with check (auth.uid() is not null);

drop policy if exists "deals_update" on public.deals;
create policy "deals_update" on public.deals for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "deals_delete" on public.deals;
create policy "deals_delete" on public.deals for delete
  using (public.is_admin() or agent_id = auth.uid());

-- investments
drop policy if exists "investments_select_all" on public.investments;
create policy "investments_select_all" on public.investments for select using (auth.uid() is not null);

drop policy if exists "investments_insert" on public.investments;
create policy "investments_insert" on public.investments for insert with check (
  public.is_admin() or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "investments_update" on public.investments;
create policy "investments_update" on public.investments for update using (
  public.is_admin() or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "investments_delete" on public.investments;
create policy "investments_delete" on public.investments for delete using (public.is_admin());

-- financial_transactions
drop policy if exists "financial_select" on public.financial_transactions;
create policy "financial_select" on public.financial_transactions for select using (
  public.is_admin()
  or exists (select 1 from public.deals d where d.id = deal_id and d.agent_id = auth.uid())
  or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "financial_insert_admin" on public.financial_transactions;
create policy "financial_insert_admin" on public.financial_transactions for insert with check (public.is_admin());

drop policy if exists "financial_update_admin" on public.financial_transactions;
create policy "financial_update_admin" on public.financial_transactions for update using (public.is_admin());

drop policy if exists "financial_delete_admin" on public.financial_transactions;
create policy "financial_delete_admin" on public.financial_transactions for delete using (public.is_admin());

-- =====================================================================
-- 5. OPTIONAL — sample reference data for cities
-- Safe to skip or delete afterwards. Comment out this block if you don't want it.
-- =====================================================================

insert into public.cities (name, country, region, avg_price_per_sqm, market_trend, growth_rate, population)
select * from (values
  ('Manila', 'Philippines', 'NCR', 4200.00, 'rising', 6.50, 1846513),
  ('Taguig', 'Philippines', 'NCR', 5800.00, 'rising', 8.20, 886722),
  ('Cebu City', 'Philippines', 'Central Visayas', 2600.00, 'rising', 5.10, 964169),
  ('Davao City', 'Philippines', 'Davao Region', 2100.00, 'stable', 3.40, 1776949)
) as v(name, country, region, avg_price_per_sqm, market_trend, growth_rate, population)
where not exists (select 1 from public.cities where cities.name = v.name);

-- =====================================================================
-- 6. AFTER YOU RUN THIS: promote your own account to admin
-- 1) Sign up once from the app (creates your auth user + agent profile)
-- 2) Then run this, swapping in your email:
--
--    update public.profiles set role = 'admin' where email = 'you@example.com';
--
-- =====================================================================-- =====================================================================
-- PARCEL — Property Intelligence CRM
-- Full Supabase schema: tables, security, triggers, indexes
-- Run this entire file once in the Supabase SQL Editor (Database > SQL Editor > New query)
-- Safe to re-run: most statements use IF NOT EXISTS / OR REPLACE
-- =====================================================================

create extension if not exists pgcrypto;

-- =====================================================================
-- 1. TABLES
-- =====================================================================

-- Extends auth.users with app-level profile/role data
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null,
  role text not null default 'agent' check (role in ('admin','agent')),
  phone text,
  avatar_url text,
  commission_rate numeric(5,2) not null default 3.00,
  monthly_target numeric(14,2) not null default 0,
  status text not null default 'active' check (status in ('active','inactive')),
  created_at timestamptz not null default now()
);

-- Reference / market data per city
create table if not exists public.cities (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  country text not null default '',
  region text,
  avg_price_per_sqm numeric(14,2) not null default 0,
  market_trend text not null default 'stable' check (market_trend in ('rising','stable','declining')),
  growth_rate numeric(6,2) not null default 0,
  population integer,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  email text,
  phone text,
  client_type text not null default 'buyer' check (client_type in ('buyer','seller','investor','tenant')),
  budget_min numeric(14,2),
  budget_max numeric(14,2),
  preferred_city_id uuid references public.cities(id) on delete set null,
  status text not null default 'lead' check (status in ('lead','active','closed','inactive')),
  source text not null default 'other' check (source in ('referral','website','social_media','walk_in','advertisement','other')),
  assigned_agent_id uuid references public.profiles(id) on delete set null,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.properties (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  address text,
  city_id uuid references public.cities(id) on delete set null,
  property_type text not null default 'apartment' check (property_type in ('apartment','villa','house','office','retail','land','warehouse')),
  listing_type text not null default 'sale' check (listing_type in ('sale','rent')),
  status text not null default 'available' check (status in ('available','reserved','sold','rented','off_market')),
  price numeric(14,2) not null default 0,
  purchase_price numeric(14,2),
  size_sqm numeric(10,2),
  bedrooms integer,
  bathrooms integer,
  agent_id uuid references public.profiles(id) on delete set null,
  listing_date date not null default current_date,
  sold_date date,
  image_url text,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.leads (
  id uuid primary key default gen_random_uuid(),
  client_id uuid references public.clients(id) on delete cascade,
  property_id uuid references public.properties(id) on delete set null,
  agent_id uuid references public.profiles(id) on delete set null,
  stage text not null default 'new' check (stage in ('new','contacted','qualified','negotiation','won','lost')),
  source text not null default 'other',
  estimated_value numeric(14,2) not null default 0,
  probability integer not null default 20 check (probability between 0 and 100),
  expected_close_date date,
  lost_reason text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.deals (
  id uuid primary key default gen_random_uuid(),
  lead_id uuid references public.leads(id) on delete set null,
  client_id uuid references public.clients(id) on delete set null,
  property_id uuid references public.properties(id) on delete set null,
  agent_id uuid references public.profiles(id) on delete set null,
  deal_type text not null default 'sale' check (deal_type in ('sale','rent','lease')),
  status text not null default 'target' check (status in ('target','in_progress','closed_won','closed_lost')),
  deal_value numeric(14,2) not null default 0,
  commission_rate numeric(5,2) not null default 3.00,
  commission_amount numeric(14,2) not null default 0,
  target_date date,
  closed_date date,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.investments (
  id uuid primary key default gen_random_uuid(),
  property_id uuid references public.properties(id) on delete set null,
  investor_client_id uuid references public.clients(id) on delete set null,
  investment_type text not null default 'purchase' check (investment_type in ('purchase','renovation','flip','rental_hold','development')),
  amount_invested numeric(14,2) not null default 0,
  expected_roi_percent numeric(6,2) not null default 0,
  actual_roi_percent numeric(6,2),
  current_value numeric(14,2),
  investment_date date not null default current_date,
  exit_date date,
  status text not null default 'active' check (status in ('active','exited')),
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.financial_transactions (
  id uuid primary key default gen_random_uuid(),
  transaction_type text not null check (transaction_type in ('income','expense','commission','maintenance','tax','other')),
  category text,
  amount numeric(14,2) not null,
  currency text not null default 'USD',
  transaction_date date not null default current_date,
  city_id uuid references public.cities(id) on delete set null,
  property_id uuid references public.properties(id) on delete set null,
  deal_id uuid references public.deals(id) on delete set null,
  investment_id uuid references public.investments(id) on delete set null,
  description text,
  created_at timestamptz not null default now()
);

-- =====================================================================
-- 2. INDEXES
-- =====================================================================

create index if not exists idx_clients_agent on public.clients(assigned_agent_id);
create index if not exists idx_clients_city on public.clients(preferred_city_id);
create index if not exists idx_properties_city on public.properties(city_id);
create index if not exists idx_properties_agent on public.properties(agent_id);
create index if not exists idx_leads_agent on public.leads(agent_id);
create index if not exists idx_leads_client on public.leads(client_id);
create index if not exists idx_leads_property on public.leads(property_id);
create index if not exists idx_deals_agent on public.deals(agent_id);
create index if not exists idx_deals_property on public.deals(property_id);
create index if not exists idx_deals_client on public.deals(client_id);
create index if not exists idx_investments_property on public.investments(property_id);
create index if not exists idx_financial_property on public.financial_transactions(property_id);
create index if not exists idx_financial_deal on public.financial_transactions(deal_id);
create index if not exists idx_financial_city on public.financial_transactions(city_id);
create index if not exists idx_financial_date on public.financial_transactions(transaction_date);

-- =====================================================================
-- 3. FUNCTIONS & TRIGGERS
-- =====================================================================

-- Auto-create a profile row whenever someone signs up via Supabase Auth.
-- Role always starts as 'agent' — promote the first admin manually (see bottom of file).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', split_part(new.email, '@', 1)),
    new.email,
    'agent'
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Generic updated_at stamper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_clients_updated_at on public.clients;
create trigger trg_clients_updated_at before update on public.clients
  for each row execute function public.set_updated_at();

drop trigger if exists trg_properties_updated_at on public.properties;
create trigger trg_properties_updated_at before update on public.properties
  for each row execute function public.set_updated_at();

drop trigger if exists trg_leads_updated_at on public.leads;
create trigger trg_leads_updated_at before update on public.leads
  for each row execute function public.set_updated_at();

drop trigger if exists trg_deals_updated_at on public.deals;
create trigger trg_deals_updated_at before update on public.deals
  for each row execute function public.set_updated_at();

-- Helper used inside RLS policies: is the current logged-in user an admin?
create or replace function public.is_admin()
returns boolean
language sql
security definer
stable
as $$
  select exists (
    select 1 from public.profiles where id = auth.uid() and role = 'admin'
  );
$$;

-- =====================================================================
-- 4. ROW LEVEL SECURITY
-- Model: admins see/manage everything. Agents see everything needed for
-- market insight (read), but can only create/edit records assigned to them.
-- =====================================================================

alter table public.profiles enable row level security;
alter table public.cities enable row level security;
alter table public.clients enable row level security;
alter table public.properties enable row level security;
alter table public.leads enable row level security;
alter table public.deals enable row level security;
alter table public.investments enable row level security;
alter table public.financial_transactions enable row level security;

-- profiles
drop policy if exists "profiles_select_all" on public.profiles;
create policy "profiles_select_all" on public.profiles for select using (auth.uid() is not null);

drop policy if exists "profiles_update_own_or_admin" on public.profiles;
create policy "profiles_update_own_or_admin" on public.profiles for update
  using (auth.uid() = id or public.is_admin());

drop policy if exists "profiles_delete_admin_only" on public.profiles;
create policy "profiles_delete_admin_only" on public.profiles for delete
  using (public.is_admin());

-- cities
drop policy if exists "cities_select_all" on public.cities;
create policy "cities_select_all" on public.cities for select using (auth.uid() is not null);

drop policy if exists "cities_insert_admin" on public.cities;
create policy "cities_insert_admin" on public.cities for insert with check (public.is_admin());

drop policy if exists "cities_update_admin" on public.cities;
create policy "cities_update_admin" on public.cities for update using (public.is_admin());

drop policy if exists "cities_delete_admin" on public.cities;
create policy "cities_delete_admin" on public.cities for delete using (public.is_admin());

-- clients
drop policy if exists "clients_select" on public.clients;
create policy "clients_select" on public.clients for select
  using (public.is_admin() or assigned_agent_id = auth.uid() or assigned_agent_id is null);

drop policy if exists "clients_insert" on public.clients;
create policy "clients_insert" on public.clients for insert with check (auth.uid() is not null);

drop policy if exists "clients_update" on public.clients;
create policy "clients_update" on public.clients for update
  using (public.is_admin() or assigned_agent_id = auth.uid());

drop policy if exists "clients_delete" on public.clients;
create policy "clients_delete" on public.clients for delete using (public.is_admin());

-- properties
drop policy if exists "properties_select_all" on public.properties;
create policy "properties_select_all" on public.properties for select using (auth.uid() is not null);

drop policy if exists "properties_insert" on public.properties;
create policy "properties_insert" on public.properties for insert with check (auth.uid() is not null);

drop policy if exists "properties_update" on public.properties;
create policy "properties_update" on public.properties for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "properties_delete" on public.properties;
create policy "properties_delete" on public.properties for delete
  using (public.is_admin() or agent_id = auth.uid());

-- leads
drop policy if exists "leads_select" on public.leads;
create policy "leads_select" on public.leads for select
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "leads_insert" on public.leads;
create policy "leads_insert" on public.leads for insert with check (auth.uid() is not null);

drop policy if exists "leads_update" on public.leads;
create policy "leads_update" on public.leads for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "leads_delete" on public.leads;
create policy "leads_delete" on public.leads for delete
  using (public.is_admin() or agent_id = auth.uid());

-- deals
drop policy if exists "deals_select" on public.deals;
create policy "deals_select" on public.deals for select
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "deals_insert" on public.deals;
create policy "deals_insert" on public.deals for insert with check (auth.uid() is not null);

drop policy if exists "deals_update" on public.deals;
create policy "deals_update" on public.deals for update
  using (public.is_admin() or agent_id = auth.uid());

drop policy if exists "deals_delete" on public.deals;
create policy "deals_delete" on public.deals for delete
  using (public.is_admin() or agent_id = auth.uid());

-- investments
drop policy if exists "investments_select_all" on public.investments;
create policy "investments_select_all" on public.investments for select using (auth.uid() is not null);

drop policy if exists "investments_insert" on public.investments;
create policy "investments_insert" on public.investments for insert with check (
  public.is_admin() or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "investments_update" on public.investments;
create policy "investments_update" on public.investments for update using (
  public.is_admin() or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "investments_delete" on public.investments;
create policy "investments_delete" on public.investments for delete using (public.is_admin());

-- financial_transactions
drop policy if exists "financial_select" on public.financial_transactions;
create policy "financial_select" on public.financial_transactions for select using (
  public.is_admin()
  or exists (select 1 from public.deals d where d.id = deal_id and d.agent_id = auth.uid())
  or exists (select 1 from public.properties p where p.id = property_id and p.agent_id = auth.uid())
);

drop policy if exists "financial_insert_admin" on public.financial_transactions;
create policy "financial_insert_admin" on public.financial_transactions for insert with check (public.is_admin());

drop policy if exists "financial_update_admin" on public.financial_transactions;
create policy "financial_update_admin" on public.financial_transactions for update using (public.is_admin());

drop policy if exists "financial_delete_admin" on public.financial_transactions;
create policy "financial_delete_admin" on public.financial_transactions for delete using (public.is_admin());

-- =====================================================================
-- 5. OPTIONAL — sample reference data for cities
-- Safe to skip or delete afterwards. Comment out this block if you don't want it.
-- =====================================================================

insert into public.cities (name, country, region, avg_price_per_sqm, market_trend, growth_rate, population)
select * from (values
  ('Manila', 'Philippines', 'NCR', 4200.00, 'rising', 6.50, 1846513),
  ('Taguig', 'Philippines', 'NCR', 5800.00, 'rising', 8.20, 886722),
  ('Cebu City', 'Philippines', 'Central Visayas', 2600.00, 'rising', 5.10, 964169),
  ('Davao City', 'Philippines', 'Davao Region', 2100.00, 'stable', 3.40, 1776949)
) as v(name, country, region, avg_price_per_sqm, market_trend, growth_rate, population)
where not exists (select 1 from public.cities where cities.name = v.name);

-- =====================================================================
-- 6. AFTER YOU RUN THIS: promote your own account to admin
-- 1) Sign up once from the app (creates your auth user + agent profile)
-- 2) Then run this, swapping in your email:
--
--    update public.profiles set role = 'admin' where email = 'you@example.com';
--
-- =====================================================================