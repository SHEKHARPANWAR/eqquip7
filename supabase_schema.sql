-- ==========================================
-- Syrma SGS Equipment Management System
-- Supabase Schema Setup (Supabase Auth enforced)
-- ==========================================
-- Run this once in your Supabase project's SQL Editor.
-- After running it, create login accounts under
-- Authentication -> Users -> Add user. Only those accounts
-- will be able to sign in or access equipment data.

-- 1. Equipment table
create table if not exists public.equipment (
  asset_number text primary key,
  serial_number text not null,
  machine_name text not null,
  calibration_due_date date not null,
  location text not null,
  equipment_owner text not null,
  department text not null,
  equipment_status text not null,
  remarks text,
  documents jsonb default '[]'::jsonb,
  created_at timestamp with time zone default timezone('utc'::text, now()) not null
);

-- 2. Indexes for filtering/searching
create index if not exists idx_equipment_status on public.equipment (equipment_status);
create index if not exists idx_equipment_dept on public.equipment (department);
create index if not exists idx_equipment_owner on public.equipment (equipment_owner);

-- 3. Enable Row Level Security
alter table public.equipment enable row level security;

-- 4. Drop any old/public policies, then create policies that only allow
--    access to users who are actually signed in via Supabase Auth.
drop policy if exists "Allow everyone full access to equipment" on public.equipment;
drop policy if exists "Enable read access for authenticated users" on public.equipment;
drop policy if exists "Enable insert access for authenticated users" on public.equipment;
drop policy if exists "Enable update access for authenticated users" on public.equipment;
drop policy if exists "Enable delete access for authenticated users" on public.equipment;

create policy "Authenticated read equipment" on public.equipment
  for select to authenticated using (true);

create policy "Authenticated insert equipment" on public.equipment
  for insert to authenticated with check (true);

create policy "Authenticated update equipment" on public.equipment
  for update to authenticated using (true) with check (true);

create policy "Authenticated delete equipment" on public.equipment
  for delete to authenticated using (true);

-- 5. Storage bucket for uploaded certificate/calibration documents
insert into storage.buckets (id, name, public)
values ('documents', 'documents', true)
on conflict (id) do nothing;

drop policy if exists "Allow public read/write access to documents bucket objects" on storage.objects;
drop policy if exists "Allow authenticated users to view files" on storage.objects;
drop policy if exists "Allow authenticated users to upload files" on storage.objects;
drop policy if exists "Allow authenticated users to update files" on storage.objects;
drop policy if exists "Allow authenticated users to delete files" on storage.objects;

create policy "Authenticated view documents" on storage.objects
  for select to authenticated using (bucket_id = 'documents');

create policy "Authenticated upload documents" on storage.objects
  for insert to authenticated with check (bucket_id = 'documents');

create policy "Authenticated update documents" on storage.objects
  for update to authenticated using (bucket_id = 'documents') with check (bucket_id = 'documents');

create policy "Authenticated delete documents" on storage.objects
  for delete to authenticated using (bucket_id = 'documents');

-- 6. The old local "app_users" table is no longer used — Supabase Auth
--    handles accounts now. Drop it if it exists from a previous setup.
drop table if exists public.app_users;

-- ==========================================
-- After running this:
-- Go to Authentication -> Users in your Supabase dashboard and click
-- "Add user" to create each person's login (email + password).
-- Optionally set user_metadata on each account, e.g.:
--   { "full_name": "Shreya Sahu", "role": "Admin" }
-- "role": "Admin" unlocks the in-app admin-only areas; any other value
-- (or none) signs the user in as a standard member.
-- ==========================================
