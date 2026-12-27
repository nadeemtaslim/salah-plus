-- SALAH PLUS — Supabase / PostgreSQL Database Schema & RLS Migrations
-- Package: com.salahplus.app | License: Free Forever (No ads/subscriptions)
-- Apply via Supabase SQL Editor or psql migration runner.

create extension if not exists "pgcrypto";

-- 1. Registered Mosques (Verification required before public verified badge)
create table if not exists public.mosques (
    id uuid primary key default gen_random_uuid(),
    slug text unique not null,
    name text not null,
    address text not null,
    locality text,
    city text not null,
    state text not null,
    country text not null default 'India',
    latitude double precision not null,
    longitude double precision not null,
    timezone text not null default 'Asia/Kolkata',
    contact_phone text,
    has_wudu boolean not null default false,
    has_women_area boolean not null default false,
    has_parking boolean not null default false,
    has_wheelchair_access boolean not null default false,
    has_ac boolean not null default false,
    is_verified boolean not null default false,
    verified_at timestamptz,
    verified_by uuid references auth.users(id),
    qr_payload text generated always as ('salahplus://masjid/' || id::text) stored,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- 2. Mosque Staff / Admins (Role-Based Access Control)
create table if not exists public.mosque_staff (
    mosque_id uuid not null references public.mosques(id) on delete cascade,
    user_id uuid not null references auth.users(id) on delete cascade,
    role text not null check (role in ('owner', 'admin', 'editor', 'moderator')),
    created_at timestamptz not null default now(),
    primary key (mosque_id, user_id)
);

-- 3. Private Verification Documents (NEVER publicly readable!)
create table if not exists public.mosque_verification_docs (
    id uuid primary key default gen_random_uuid(),
    mosque_id uuid not null references public.mosques(id) on delete cascade,
    submitted_by uuid not null references auth.users(id),
    document_path text not null,
    status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
    reviewer_note text,
    created_at timestamptz not null default now()
);

-- 4. Prayer Timetables (Waqt, Azan, Jamaat strictly separated; validity range enforced)
create table if not exists public.mosque_timetables (
    id uuid primary key default gen_random_uuid(),
    mosque_id uuid not null references public.mosques(id) on delete cascade,
    schedule_type text not null default 'daily' check (schedule_type in ('daily', 'ramadan', 'eid', 'seasonal', 'temporary')),
    valid_from date not null,
    valid_until date not null,
    fajr_waqt text, fajr_azan text, fajr_jamaat text,
    dhuhr_waqt text, dhuhr_azan text, dhuhr_jamaat text,
    asr_waqt text, asr_azan text, asr_jamaat text,
    maghrib_waqt text, maghrib_azan text, maghrib_jamaat text,
    isha_waqt text, isha_azan text, isha_jamaat text,
    jummah_sessions jsonb not null default '[]'::jsonb,
    notes text,
    published_by uuid references auth.users(id),
    created_at timestamptz not null default now(),
    check (valid_until >= valid_from)
);

-- 5. Mosque Announcements
create table if not exists public.mosque_announcements (
    id uuid primary key default gen_random_uuid(),
    mosque_id uuid not null references public.mosques(id) on delete cascade,
    title text not null,
    body text not null,
    expires_at timestamptz,
    created_by uuid references auth.users(id),
    created_at timestamptz not null default now()
);

-- 6. Audit Log for Moderation & Timetable History
create table if not exists public.audit_logs (
    id bigserial primary key,
    mosque_id uuid references public.mosques(id) on delete set null,
    actor_id uuid references auth.users(id),
    action text not null,
    payload jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default now()
);

-- 7. User Reports for Incorrect Schedules / Info
create table if not exists public.content_reports (
    id uuid primary key default gen_random_uuid(),
    category text not null,
    reference_id text,
    description text not null,
    status text not null default 'open' check (status in ('open', 'reviewing', 'resolved', 'dismissed')),
    created_at timestamptz not null default now()
);

-- Enable Row Level Security (RLS)
alter table public.mosques enable row level security;
alter table public.mosque_staff enable row level security;
alter table public.mosque_verification_docs enable row level security;
alter table public.mosque_timetables enable row level security;
alter table public.mosque_announcements enable row level security;
alter table public.audit_logs enable row level security;
alter table public.content_reports enable row level security;

-- Public READ only for verified mosques & their published timetables/announcements (no login required for users!)
create policy "Public read verified mosques" on public.mosques
    for select using (is_verified = true);

create policy "Public read published timetables" on public.mosque_timetables
    for select using (exists (select 1 from public.mosques m where m.id = mosque_id and m.is_verified = true));

create policy "Public read announcements" on public.mosque_announcements
    for select using (exists (select 1 from public.mosques m where m.id = mosque_id and m.is_verified = true));

-- Authorized staff INSERT/UPDATE on their assigned mosque only
create policy "Staff manage timetables" on public.mosque_timetables
    for all using (
        exists (select 1 from public.mosque_staff s where s.mosque_id = mosque_id and s.user_id = auth.uid())
    );

create policy "Staff manage announcements" on public.mosque_announcements
    for all using (
        exists (select 1 from public.mosque_staff s where s.mosque_id = mosque_id and s.user_id = auth.uid())
    );

-- Verification documents strictly private to submitter & global moderators
create policy "Submitter view own docs" on public.mosque_verification_docs
    for select using (submitted_by = auth.uid());

-- Anyone can submit an error report anonymously (privacy-first)
create policy "Anonymous submit report" on public.content_reports
    for insert with check (true);
