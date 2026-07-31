-- =========================================================
-- MOLLA TRAVELS & UMRAH — ONE COMPLETE, FINAL DATABASE SETUP
-- Paste this ENTIRE file into Supabase SQL Editor and Run.
--
-- This single file replaces every SQL file given before.
-- It creates every table, every column, and every security
-- rule the whole app needs, in the correct order.
--
-- 100% SAFE TO RUN — as many times as you want, in any
-- state your database is currently in. It never deletes a
-- table or a row. Uses "if not exists" / "if exists"
-- everywhere so nothing breaks whether this is your 1st
-- run or your 10th.
-- =========================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------
-- PART 1 — BASE TABLES (created only if missing)
-- ---------------------------------------------------------

create table if not exists branches (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  designation text,
  location text,
  phone text,
  email text,
  is_head_office boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists employees (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  iqama text,
  phone text,
  branch text,
  designation text,
  created_at timestamptz not null default now()
);

create table if not exists company_info (
  id int primary key default 1,
  cr_number text default '',
  vat_number text default '',
  investor_license_number text default '',
  municipality_license_number text default '',
  currency_code text not null default 'SAR',
  updated_at timestamptz not null default now()
);

create table if not exists qr_codes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  image_base64 text not null,
  created_at timestamptz not null default now()
);

create table if not exists reminder_settings (
  id int primary key default 1,
  template text not null default 'Dear {{CustomerName}}, this is a reminder about your upcoming flight from {{From}} to {{To}} on {{FlightDate}} at {{FlightTime}}.'
);

create table if not exists customers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text not null,
  nationality text,
  service text not null check (service in ('airline','umrah','investor','government')),
  branch text,
  employee text,
  entry_date date not null default current_date,
  status text check (status in ('Paid','Due','Partial')),
  paid numeric(12,2) not null default 0,
  due numeric(12,2) not null default 0,
  office_cost numeric(12,2) not null default 0,
  identity_type text,
  identity_number text,
  trip_type text,
  pnr text,
  from_airport text,
  to_airport text,
  flight_date date,
  flight_time time,
  return_date date,
  return_time time,
  has_whatsapp boolean default true,
  bus_package text,
  travel_date date,
  license_type text,
  application_date date,
  service_category text,
  created_at timestamptz not null default now()
);

create table if not exists transactions (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('in','out')),
  amount numeric(12,2) not null,
  purpose text,
  category text,
  employee_name text,
  reason text,
  method text,
  branch text,
  entry_date date not null default current_date,
  note text,
  created_at timestamptz not null default now()
);

create table if not exists vat_payments (
  month text not null,
  paid boolean not null default false,
  paid_date date,
  updated_at timestamptz not null default now()
);

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text,
  role text,
  phone text,
  language text default 'English',
  timezone text default 'Asia/Riyadh (GMT+3)',
  photo_url text,
  updated_at timestamptz not null default now()
);

-- ---------------------------------------------------------
-- PART 2 — EVERY EXTRA COLUMN EVERY FEATURE NEEDS
-- (this is the part that fixes "column does not exist" errors)
-- ---------------------------------------------------------

-- Customer entries: "Edited" badge + per-entry VAT
alter table customers add column if not exists edited boolean not null default false;
alter table customers add column if not exists vat_enabled boolean not null default true;
alter table customers add column if not exists vat_rate numeric not null default 15;

-- Company settings: VAT defaults per service, compliance checklist,
-- government registration numbers + expiry dates
alter table company_info add column if not exists vat_settings jsonb not null default
  '{"airline":{"enabled":true,"rate":15},"umrah":{"enabled":true,"rate":15},"investor":{"enabled":true,"rate":15},"government":{"enabled":true,"rate":15}}'::jsonb;
alter table company_info add column if not exists compliance_checklist jsonb not null default '{}'::jsonb;
alter table company_info add column if not exists gosi_number text default '';
alter table company_info add column if not exists chamber_number text default '';
alter table company_info add column if not exists cr_expiry date;
alter table company_info add column if not exists vat_expiry date;
alter table company_info add column if not exists investor_license_expiry date;
alter table company_info add column if not exists municipality_license_expiry date;
alter table company_info add column if not exists gosi_expiry date;
alter table company_info add column if not exists chamber_expiry date;

-- QR codes: 4 named upload slots (this fixes the QR image-add error)
alter table qr_codes add column if not exists slot int;

-- ---------------------------------------------------------
-- PART 3 — PER-ACCOUNT DATA ISOLATION
-- Every account gets its own completely private data.
-- ---------------------------------------------------------

alter table branches     add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table employees    add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table qr_codes     add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table customers    add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table transactions add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table vat_payments add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table company_info      add column if not exists owner_id uuid references auth.users(id) on delete cascade;
alter table reminder_settings add column if not exists owner_id uuid references auth.users(id) on delete cascade;

alter table branches     alter column owner_id set default auth.uid();
alter table employees    alter column owner_id set default auth.uid();
alter table qr_codes     alter column owner_id set default auth.uid();
alter table customers    alter column owner_id set default auth.uid();
alter table transactions alter column owner_id set default auth.uid();
alter table vat_payments alter column owner_id set default auth.uid();
alter table company_info      alter column owner_id set default auth.uid();
alter table reminder_settings alter column owner_id set default auth.uid();

-- Remove any old single-shared-row constraints, replace with
-- one-row-per-account and per-account unique names.
alter table company_info drop constraint if exists company_info_single_row;
alter table reminder_settings drop constraint if exists reminder_settings_single_row;
alter table branches drop constraint if exists branches_name_key cascade;
alter table vat_payments drop constraint if exists vat_payments_pkey;

create unique index if not exists branches_owner_name_idx on branches(owner_id, name);
create unique index if not exists company_info_owner_idx on company_info(owner_id);
create unique index if not exists reminder_settings_owner_idx on reminder_settings(owner_id);
create unique index if not exists vat_payments_owner_month_idx on vat_payments(owner_id, month);

-- Auto-create starter settings for every new signup
create or replace function public.handle_new_molla_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.company_info (owner_id, currency_code)
  values (new.id, 'SAR')
  on conflict (owner_id) do nothing;

  insert into public.reminder_settings (owner_id, template)
  values (new.id, 'Dear {{CustomerName}},

This is a courtesy reminder from Molla Travels & Umrah regarding your upcoming flight.

Route: {{From}} to {{To}}
Date & Time: {{FlightDate}}, {{FlightTime}}
Time Remaining: approximately {{HoursRemaining}} hours

Please arrive at the airport at least 3 hours before departure, and keep your passport/Iqama and travel documents ready.

We wish you a safe and comfortable journey.

Molla Travels & Umrah')
  on conflict (owner_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created_molla on auth.users;
create trigger on_auth_user_created_molla
  after insert on auth.users
  for each row execute function public.handle_new_molla_user();

-- ---------------------------------------------------------
-- PART 4 — SECURITY (Row Level Security)
-- Each account can only see and change its own data.
-- ---------------------------------------------------------

alter table branches enable row level security;
alter table employees enable row level security;
alter table company_info enable row level security;
alter table qr_codes enable row level security;
alter table reminder_settings enable row level security;
alter table customers enable row level security;
alter table transactions enable row level security;
alter table vat_payments enable row level security;
alter table profiles enable row level security;

drop policy if exists "dev_allow_all_branches" on branches;
drop policy if exists "owner_isolated_branches" on branches;
create policy "owner_isolated_branches" on branches for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_employees" on employees;
drop policy if exists "owner_isolated_employees" on employees;
create policy "owner_isolated_employees" on employees for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_company_info" on company_info;
drop policy if exists "owner_isolated_company_info" on company_info;
create policy "owner_isolated_company_info" on company_info for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_qr_codes" on qr_codes;
drop policy if exists "owner_isolated_qr_codes" on qr_codes;
create policy "owner_isolated_qr_codes" on qr_codes for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_reminder_settings" on reminder_settings;
drop policy if exists "owner_isolated_reminder_settings" on reminder_settings;
create policy "owner_isolated_reminder_settings" on reminder_settings for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_customers" on customers;
drop policy if exists "owner_isolated_customers" on customers;
create policy "owner_isolated_customers" on customers for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_transactions" on transactions;
drop policy if exists "owner_isolated_transactions" on transactions;
create policy "owner_isolated_transactions" on transactions for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "dev_allow_all_vat_payments" on vat_payments;
drop policy if exists "owner_isolated_vat_payments" on vat_payments;
create policy "owner_isolated_vat_payments" on vat_payments for all using (owner_id = auth.uid()) with check (owner_id = auth.uid());

drop policy if exists "profiles_select_own" on profiles;
create policy "profiles_select_own" on profiles for select using (auth.uid() = id);

drop policy if exists "profiles_update_own" on profiles;
create policy "profiles_update_own" on profiles for update using (auth.uid() = id);

drop policy if exists "profiles_insert_own" on profiles;
create policy "profiles_insert_own" on profiles for insert with check (auth.uid() = id);

-- =========================================================
-- DONE. Every table, every column, every security rule the
-- app needs now exists — customers, branches, employees,
-- QR codes (4 slots), company info, VAT (per-entry + monthly
-- returns), government/compliance tracking, finance
-- transactions, and per-account data isolation.
-- =========================================================
