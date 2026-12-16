-- UtangTracker V2 cloud sync foundation.
-- Each signed-in owner has exactly one private JSON snapshot. Local-first writes remain available offline.
create table if not exists public.store_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.store_backups enable row level security;
revoke all on table public.store_backups from anon;
grant select, insert, update, delete on table public.store_backups to authenticated;
drop policy if exists "Owners can read their own backup" on public.store_backups;
create policy "Owners can read their own backup"
  on public.store_backups for select to authenticated
  using ((select auth.uid()) = user_id);
drop policy if exists "Owners can create their own backup" on public.store_backups;
create policy "Owners can create their own backup"
  on public.store_backups for insert to authenticated
  with check ((select auth.uid()) = user_id);
drop policy if exists "Owners can update their own backup" on public.store_backups;
create policy "Owners can update their own backup"
  on public.store_backups for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
drop policy if exists "Owners can delete their own backup" on public.store_backups;
create policy "Owners can delete their own backup"
  on public.store_backups for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Share-link records are private to the owner. Public customers will only read through
-- a server-side Edge Function that validates a high-entropy token and returns a minimal DTO.
create table if not exists public.customer_share_links (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  customer_id text not null,
  token_hash text not null unique,
  active boolean not null default true,
  expires_at timestamptz,
  created_at timestamptz not null default now()
);
alter table public.customer_share_links enable row level security;
revoke all on table public.customer_share_links from anon;
grant select, insert, update, delete on table public.customer_share_links to authenticated;
drop policy if exists "Owners manage their own share links" on public.customer_share_links;
create policy "Owners manage their own share links"
  on public.customer_share_links for all to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

-- Payment/subscription state is server-managed; clients must never grant themselves premium access.
create table if not exists public.store_subscriptions (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null default 'free' check (plan in ('free','premium')),
  status text not null default 'inactive' check (status in ('inactive','pending','active','expired','cancelled')),
  current_period_end timestamptz,
  updated_at timestamptz not null default now()
);
alter table public.store_subscriptions enable row level security;
revoke all on table public.store_subscriptions from anon;
grant select on table public.store_subscriptions to authenticated;
drop policy if exists "Owners can view their subscription" on public.store_subscriptions;
create policy "Owners can view their subscription"
  on public.store_subscriptions for select to authenticated
  using ((select auth.uid()) = user_id);
