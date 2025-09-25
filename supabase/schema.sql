
-- =========================================================
-- Esquema base — Clínica San Agustín (Supabase / Postgres)
-- =========================================================

-- Perfiles de usuario (vinculado con auth.users via user_id)
create table if not exists public.users_profile (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null,
  role text not null check (role in ('patient','therapist','admin')),
  full_name text,
  phone text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Terapeutas (opcional: mapeo extra)
create table if not exists public.therapists (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null,
  specialty text,
  created_at timestamptz default now()
);

-- Pacientes
create table if not exists public.patients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid unique not null,
  therapist_id uuid references public.therapists(id),
  emergency_contact text,
  created_at timestamptz default now()
);

-- Check‑ins
create table if not exists public.checkins (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  created_at timestamptz default now(),
  mood int not null check (mood between 0 and 10),
  craving int not null check (craving between 0 and 10),
  sleep_hours int check (sleep_hours between 0 and 24),
  triggers text[],
  notes text
);

-- Citas
create table if not exists public.appointments (
  id uuid primary key default gen_random_uuid(),
  patient_id uuid not null references public.patients(id),
  therapist_id uuid references public.therapists(id),
  reason text not null,
  modality text not null check (modality in ('presencial','virtual')),
  urgency text not null check (urgency in ('alta','media','baja')),
  preferred_datetimes timestamptz[],
  status text not null default 'pedido' check (status in ('pedido','confirmado','rechazado','cancelado')),
  created_at timestamptz default now(),
  assigned_at timestamptz
);

-- Alertas
create table if not exists public.alerts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  level text not null check (level in ('none','amber','red')),
  reasons text[],
  created_at timestamptz default now(),
  handled_by uuid references public.therapists(id)
);

-- Índices
create index if not exists idx_checkins_user on public.checkins(user_id, created_at desc);
create index if not exists idx_appointments_patient on public.appointments(patient_id, created_at desc);

-- =========================================================
-- RLS & Policies
-- =========================================================
alter table public.users_profile enable row level security;
alter table public.therapists enable row level security;
alter table public.patients enable row level security;
alter table public.checkins enable row level security;
alter table public.appointments enable row level security;
alter table public.alerts enable row level security;

-- Visibilidad por defecto: nadie (políticas explícitas abajo)
-- Policies pacientes/usuarios: el owner ve lo suyo; terapeutas/admin ven asignados.

-- users_profile
create policy "patients_see_own_profile" on public.users_profile
for select using (auth.uid() = user_id);

create policy "insert_own_profile" on public.users_profile
for insert with check (auth.uid() = user_id);

create policy "update_own_profile" on public.users_profile
for update using (auth.uid() = user_id);

-- therapists/admin pueden ver todos (ejemplo simple; normalmente usarías una claim/role en JWT)
create policy "therapists_admin_read_profiles" on public.users_profile
for select using (exists (select 1 from public.users_profile up where up.user_id = auth.uid() and up.role in ('therapist','admin')));

-- patients
create policy "patient_self" on public.patients
for select using (auth.uid() = user_id);

-- checkins: paciente ve los suyos, terapeuta asignado también
create policy "patient_owns_checkins" on public.checkins
for select using (auth.uid() = user_id);

create policy "therapist_can_see_assigned_patient_checkins" on public.checkins
for select using (exists (
  select 1 from public.patients p
  join public.therapists t on p.therapist_id = t.id
  join public.users_profile up on up.user_id = auth.uid() and up.role in ('therapist','admin')
  where p.user_id = public.checkins.user_id
));

-- appointments: paciente crea, terapeuta/admin leen
create policy "patient_insert_appointment" on public.appointments
for insert with check (exists (select 1 from public.patients p where p.id = patient_id and p.user_id = auth.uid()));

create policy "patient_read_own_appointments" on public.appointments
for select using (exists (select 1 from public.patients p where p.id = patient_id and p.user_id = auth.uid()));

create policy "therapist_admin_read_appointments" on public.appointments
for select using (exists (select 1 from public.users_profile up where up.user_id = auth.uid() and up.role in ('therapist','admin')));

