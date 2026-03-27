-- ============================================================
-- ESTAUNI SL — Microsimulación Educativa
-- Schema Supabase / PostgreSQL
-- ============================================================

-- ─── TABLAS ───────────────────────────────────────────────

create table if not exists sesiones (
  id              uuid primary key default gen_random_uuid(),
  codigo_sesion   text unique not null,
  escenario_macro jsonb not null,
  fecha           timestamptz default now(),
  activa          boolean default true,
  nombre_clase    text
);

create table if not exists partidas (
  id              uuid primary key default gen_random_uuid(),
  sesion_id       uuid not null references sesiones(id) on delete cascade,
  nombre_alumno   text not null,
  -- escenario_macro incluye seed_code como campo dentro del JSONB:
  -- { campana, petroleo, gas, eurUsd, colombiaEconomia, seed_code }
  escenario_macro jsonb not null,
  fase_actual     smallint default 0,
  completada      boolean default false,
  created_at      timestamptz default now()
);

create table if not exists decisiones (
  id              uuid primary key default gen_random_uuid(),
  partida_id      uuid not null references partidas(id) on delete cascade,
  fase            smallint not null check (fase between 1 and 5),
  decisiones      jsonb not null,
  resultado       jsonb not null,
  evento_ocurrido jsonb,
  created_at      timestamptz default now()
);

create table if not exists eventos (
  id          uuid primary key default gen_random_uuid(),
  partida_id  uuid not null references partidas(id) on delete cascade,
  fase        smallint not null,
  tipo_evento text not null,
  impacto     jsonb not null,
  created_at  timestamptz default now()
);

-- ─── ÍNDICES ──────────────────────────────────────────────

create index if not exists idx_sesiones_codigo    on sesiones  (codigo_sesion);
create index if not exists idx_partidas_sesion    on partidas  (sesion_id);
create index if not exists idx_decisiones_partida on decisiones (partida_id);
create index if not exists idx_eventos_partida    on eventos   (partida_id);

-- ─── ROW LEVEL SECURITY ───────────────────────────────────

alter table sesiones  enable row level security;
alter table partidas  enable row level security;
alter table decisiones enable row level security;
alter table eventos   enable row level security;

-- Sesiones: lectura pública (cualquiera puede unirse por código)
drop policy if exists "sesiones_select" on sesiones;
create policy "sesiones_select"
  on sesiones for select using (true);

-- Sesiones: insertar (solo desde profesor — permisivo en esta versión)
drop policy if exists "sesiones_insert" on sesiones;
create policy "sesiones_insert"
  on sesiones for insert with check (true);

-- Sesiones: actualizar (el profesor puede desactivar)
drop policy if exists "sesiones_update" on sesiones;
create policy "sesiones_update"
  on sesiones for update using (true);

-- Partidas: CRUD abierto (el alumno gestiona la suya por uuid en localStorage)
drop policy if exists "partidas_select" on partidas;
create policy "partidas_select"
  on partidas for select using (true);

drop policy if exists "partidas_insert" on partidas;
create policy "partidas_insert"
  on partidas for insert with check (true);

drop policy if exists "partidas_update" on partidas;
create policy "partidas_update"
  on partidas for update using (true);

-- Decisiones: insert + select abiertos
drop policy if exists "decisiones_select" on decisiones;
create policy "decisiones_select"
  on decisiones for select using (true);

drop policy if exists "decisiones_insert" on decisiones;
create policy "decisiones_insert"
  on decisiones for insert with check (true);

-- Eventos: insert + select abiertos
drop policy if exists "eventos_select" on eventos;
create policy "eventos_select"
  on eventos for select using (true);

drop policy if exists "eventos_insert" on eventos;
create policy "eventos_insert"
  on eventos for insert with check (true);

-- ─── REALTIME ─────────────────────────────────────────────
-- Habilitar publicación Realtime para el dashboard del profesor

drop publication if exists supabase_realtime;
create publication supabase_realtime for table partidas, decisiones, sesiones;
