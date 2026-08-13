-- ═══════════════════════════════════════════════════════════════
--  GREENLANDIA · разовая настройка базы
--  Вставить целиком в Supabase → SQL Editor → Run
--  Скрипт можно запускать повторно, ничего не сломается.
-- ═══════════════════════════════════════════════════════════════

-- ── Товары ──────────────────────────────────────────────────────
create table if not exists public.products (
  id          uuid primary key default gen_random_uuid(),
  sort        int          not null default 100,
  is_visible  boolean      not null default true,
  tag         text         not null default '',
  price       text         not null default '',
  currency    text         not null default 'сом',
  features    text[]       not null default '{}',
  image_url   text,
  image_fit   text         not null default 'cover',  -- cover | contain
  created_at  timestamptz  not null default now()
);

-- ── Преимущества (блок «Почему выбирают») ───────────────────────
create table if not exists public.advantages (
  id          uuid primary key default gen_random_uuid(),
  sort        int          not null default 100,
  is_visible  boolean      not null default true,
  icon        text         not null default '',
  title       text         not null default '',
  text        text         not null default '',
  created_at  timestamptz  not null default now()
);

-- ── Тексты и контакты ───────────────────────────────────────────
create table if not exists public.settings (
  key         text primary key,
  value       text not null default '',
  updated_at  timestamptz not null default now()
);

-- ── Доступ ──────────────────────────────────────────────────────
-- Читать может кто угодно (это витрина сайта).
-- Менять — только вошедший в админку.
alter table public.products   enable row level security;
alter table public.advantages enable row level security;
alter table public.settings   enable row level security;

drop policy if exists products_read    on public.products;
drop policy if exists products_write   on public.products;
drop policy if exists advantages_read  on public.advantages;
drop policy if exists advantages_write on public.advantages;
drop policy if exists settings_read    on public.settings;
drop policy if exists settings_write   on public.settings;

create policy products_read    on public.products   for select using (true);
create policy products_write   on public.products   for all
  using (auth.uid() is not null) with check (auth.uid() is not null);

create policy advantages_read  on public.advantages for select using (true);
create policy advantages_write on public.advantages for all
  using (auth.uid() is not null) with check (auth.uid() is not null);

create policy settings_read    on public.settings   for select using (true);
create policy settings_write   on public.settings   for all
  using (auth.uid() is not null) with check (auth.uid() is not null);

-- ── Хранилище фотографий ────────────────────────────────────────
insert into storage.buckets (id, name, public, file_size_limit)
values ('greenlandia', 'greenlandia', true, 10485760)
on conflict (id) do update set public = true, file_size_limit = 10485760;

drop policy if exists gl_photos_read   on storage.objects;
drop policy if exists gl_photos_insert on storage.objects;
drop policy if exists gl_photos_update on storage.objects;
drop policy if exists gl_photos_delete on storage.objects;

create policy gl_photos_read   on storage.objects for select
  using (bucket_id = 'greenlandia');
create policy gl_photos_insert on storage.objects for insert
  with check (bucket_id = 'greenlandia' and auth.uid() is not null);
create policy gl_photos_update on storage.objects for update
  using      (bucket_id = 'greenlandia' and auth.uid() is not null)
  with check (bucket_id = 'greenlandia' and auth.uid() is not null);
create policy gl_photos_delete on storage.objects for delete
  using (bucket_id = 'greenlandia' and auth.uid() is not null);

-- ── Проверка ────────────────────────────────────────────────────
select 'товаров' as что, count(*)::text as сколько from public.products
union all select 'преимуществ', count(*)::text from public.advantages
union all select 'настроек',    count(*)::text from public.settings;
