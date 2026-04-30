-- Initial schema for Watch The Party / GoToClub.
-- Captures the full state expected by lib/providers/app_provider.dart and
-- lib/models/*. Idempotent: safe to apply on a project that already has
-- these tables (uses IF NOT EXISTS).

create extension if not exists "pgcrypto";

-- =====================================================================
-- profiles — one row per auth.users entry
-- =====================================================================
create table if not exists public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    email text,
    role text not null default 'visitor' check (role in ('visitor', 'waiter', 'admin')),
    first_name text,
    last_name text,
    club_id uuid references public.clubs(id) on delete set null,
    favorite_clubs text[] not null default '{}',
    favorite_menu_items text[] not null default '{}',
    created_at timestamptz not null default now()
);

-- =====================================================================
-- clubs
-- =====================================================================
create table if not exists public.clubs (
    id uuid primary key default gen_random_uuid(),
    name text not null,
    address text,
    dress_code text,
    load_percent int not null default 0 check (load_percent between 0 and 100),
    image_url text,
    table_config jsonb,
    created_at timestamptz not null default now()
);

-- =====================================================================
-- menu_items
-- =====================================================================
create table if not exists public.menu_items (
    id uuid primary key default gen_random_uuid(),
    club_id uuid references public.clubs(id) on delete cascade,
    name text not null,
    category text not null,
    price int not null check (price >= 0),
    description text,
    created_at timestamptz not null default now()
);
create index if not exists menu_items_club_id_idx on public.menu_items(club_id);

-- =====================================================================
-- bookings
-- =====================================================================
create table if not exists public.bookings (
    id uuid primary key default gen_random_uuid(),
    club_id uuid references public.clubs(id) on delete cascade,
    user_id uuid references auth.users(id) on delete set null,
    table_number int not null,
    visitor_name text,
    start_time timestamptz not null default now(),
    end_time timestamptz,
    status text not null default 'active' check (status in ('active', 'cancelled', 'completed')),
    created_at timestamptz not null default now()
);
create index if not exists bookings_club_id_idx on public.bookings(club_id);
create index if not exists bookings_user_id_idx on public.bookings(user_id);

-- =====================================================================
-- orders
-- =====================================================================
create table if not exists public.orders (
    id uuid primary key default gen_random_uuid(),
    club_id uuid references public.clubs(id) on delete cascade,
    user_id uuid references auth.users(id) on delete set null,
    booking_id uuid references public.bookings(id) on delete set null,
    table_number int not null,
    item_name text not null,
    price int not null check (price >= 0),
    status text not null default 'pending' check (status in ('pending', 'preparing', 'served', 'paid', 'cancelled')),
    created_at timestamptz not null default now()
);
create index if not exists orders_club_id_idx on public.orders(club_id);
create index if not exists orders_user_id_idx on public.orders(user_id);

-- =====================================================================
-- reviews
-- =====================================================================
create table if not exists public.reviews (
    id uuid primary key default gen_random_uuid(),
    club_id uuid references public.clubs(id) on delete cascade,
    user_id uuid references auth.users(id) on delete set null,
    rating int not null check (rating between 1 and 5),
    comment text,
    created_at timestamptz not null default now()
);
create index if not exists reviews_club_id_idx on public.reviews(club_id);

-- =====================================================================
-- waiter_calls
-- =====================================================================
create table if not exists public.waiter_calls (
    id uuid primary key default gen_random_uuid(),
    club_id uuid references public.clubs(id) on delete cascade,
    user_id uuid references auth.users(id) on delete set null,
    table_number int not null,
    status text not null default 'pending' check (status in ('pending', 'resolved')),
    created_at timestamptz not null default now()
);
create index if not exists waiter_calls_club_id_idx on public.waiter_calls(club_id);

-- =====================================================================
-- Helper: role lookup used across policies.
-- =====================================================================
create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = public
as $$
    select role from public.profiles where id = auth.uid()
$$;

-- =====================================================================
-- Row Level Security
-- =====================================================================
alter table public.profiles      enable row level security;
alter table public.clubs         enable row level security;
alter table public.menu_items    enable row level security;
alter table public.bookings      enable row level security;
alter table public.orders        enable row level security;
alter table public.reviews       enable row level security;
alter table public.waiter_calls  enable row level security;

-- profiles -------------------------------------------------------------
drop policy if exists profiles_select_all      on public.profiles;
drop policy if exists profiles_insert_self     on public.profiles;
drop policy if exists profiles_update_self     on public.profiles;
drop policy if exists profiles_update_admin    on public.profiles;

create policy profiles_select_all on public.profiles
    for select using (true);

create policy profiles_insert_self on public.profiles
    for insert with check (id = auth.uid());

create policy profiles_update_self on public.profiles
    for update using (id = auth.uid());

create policy profiles_update_admin on public.profiles
    for update using (public.current_user_role() = 'admin');

-- clubs ----------------------------------------------------------------
drop policy if exists clubs_select_all   on public.clubs;
drop policy if exists clubs_modify_admin on public.clubs;

create policy clubs_select_all on public.clubs
    for select using (true);

create policy clubs_modify_admin on public.clubs
    for all
    using (public.current_user_role() = 'admin')
    with check (public.current_user_role() = 'admin');

-- menu_items -----------------------------------------------------------
drop policy if exists menu_items_select_all   on public.menu_items;
drop policy if exists menu_items_modify_admin on public.menu_items;

create policy menu_items_select_all on public.menu_items
    for select using (true);

create policy menu_items_modify_admin on public.menu_items
    for all
    using (public.current_user_role() = 'admin')
    with check (public.current_user_role() = 'admin');

-- bookings -------------------------------------------------------------
drop policy if exists bookings_select_self_or_staff on public.bookings;
drop policy if exists bookings_insert_self          on public.bookings;
drop policy if exists bookings_update_self_or_staff on public.bookings;

create policy bookings_select_self_or_staff on public.bookings
    for select using (
        user_id = auth.uid()
        or public.current_user_role() in ('admin', 'waiter')
    );

create policy bookings_insert_self on public.bookings
    for insert with check (user_id = auth.uid() or user_id is null);

create policy bookings_update_self_or_staff on public.bookings
    for update using (
        user_id = auth.uid()
        or public.current_user_role() in ('admin', 'waiter')
    );

-- orders ---------------------------------------------------------------
drop policy if exists orders_select_self_or_staff on public.orders;
drop policy if exists orders_insert_self          on public.orders;
drop policy if exists orders_update_staff         on public.orders;

create policy orders_select_self_or_staff on public.orders
    for select using (
        user_id = auth.uid()
        or public.current_user_role() in ('admin', 'waiter')
    );

create policy orders_insert_self on public.orders
    for insert with check (user_id = auth.uid() or user_id is null);

create policy orders_update_staff on public.orders
    for update using (public.current_user_role() in ('admin', 'waiter'));

-- reviews --------------------------------------------------------------
drop policy if exists reviews_select_all        on public.reviews;
drop policy if exists reviews_insert_authed     on public.reviews;
drop policy if exists reviews_update_self       on public.reviews;
drop policy if exists reviews_delete_self_admin on public.reviews;

create policy reviews_select_all on public.reviews
    for select using (true);

create policy reviews_insert_authed on public.reviews
    for insert with check (auth.uid() is not null);

create policy reviews_update_self on public.reviews
    for update using (user_id = auth.uid());

create policy reviews_delete_self_admin on public.reviews
    for delete using (
        user_id = auth.uid()
        or public.current_user_role() = 'admin'
    );

-- waiter_calls ---------------------------------------------------------
drop policy if exists waiter_calls_select_staff_or_self on public.waiter_calls;
drop policy if exists waiter_calls_insert_authed        on public.waiter_calls;
drop policy if exists waiter_calls_modify_staff         on public.waiter_calls;
drop policy if exists waiter_calls_delete_staff         on public.waiter_calls;

create policy waiter_calls_select_staff_or_self on public.waiter_calls
    for select using (
        user_id = auth.uid()
        or public.current_user_role() in ('admin', 'waiter')
    );

create policy waiter_calls_insert_authed on public.waiter_calls
    for insert with check (auth.uid() is not null);

create policy waiter_calls_modify_staff on public.waiter_calls
    for update using (public.current_user_role() in ('admin', 'waiter'));

create policy waiter_calls_delete_staff on public.waiter_calls
    for delete using (public.current_user_role() in ('admin', 'waiter'));
