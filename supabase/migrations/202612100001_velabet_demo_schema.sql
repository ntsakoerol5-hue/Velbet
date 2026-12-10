-- VelaBet demo backend foundation (Supabase/PostgreSQL)
-- Virtual credits only. This schema intentionally has NO deposits, withdrawals,
-- payment-provider integration, cash prizes, or real-money settlement.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Player',
  role text not null default 'player' check (role in ('player','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.demo_wallets (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  balance numeric(12,2) not null default 1000.00 check (balance >= 0),
  updated_at timestamptz not null default now()
);

create table if not exists public.demo_rounds (
  id uuid primary key default gen_random_uuid(),
  round_number bigint generated always as identity unique,
  status text not null default 'scheduled' check (status in ('scheduled','running','crashed','cancelled')),
  started_at timestamptz,
  ended_at timestamptz,
  crash_multiplier numeric(10,2),
  created_at timestamptz not null default now(),
  check (crash_multiplier is null or crash_multiplier >= 1.00)
);

create table if not exists public.demo_bets (
  id uuid primary key default gen_random_uuid(),
  round_id uuid not null references public.demo_rounds(id),
  user_id uuid not null references public.profiles(id),
  stake numeric(12,2) not null check (stake > 0 and stake <= 1000),
  auto_cashout numeric(10,2) check (auto_cashout is null or auto_cashout >= 1.01),
  status text not null default 'placed' check (status in ('placed','cashed_out','lost','refunded')),
  cashout_multiplier numeric(10,2),
  virtual_return numeric(12,2) not null default 0 check (virtual_return >= 0),
  created_at timestamptz not null default now(),
  settled_at timestamptz
);

create table if not exists public.demo_ledger (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id),
  bet_id uuid references public.demo_bets(id),
  entry_type text not null check (entry_type in ('demo_credit','bet_debit','cashout_credit','round_refund','admin_adjustment')),
  amount numeric(12,2) not null,
  note text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists demo_bets_user_created_idx on public.demo_bets(user_id, created_at desc);
create index if not exists demo_bets_round_idx on public.demo_bets(round_id);
create index if not exists demo_ledger_user_created_idx on public.demo_ledger(user_id, created_at desc);

-- Create a profile and a demo-only starting wallet on registration.
create or replace function public.handle_new_velabet_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles (id, display_name)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'display_name',''), 'Player'));
  insert into public.demo_wallets (user_id, balance) values (new.id, 1000.00);
  insert into public.demo_ledger (user_id, entry_type, amount, note)
  values (new.id, 'demo_credit', 1000.00, 'Starting virtual demo credits');
  return new;
end;
$$;

drop trigger if exists on_velabet_auth_user_created on auth.users;
create trigger on_velabet_auth_user_created
after insert on auth.users
for each row execute procedure public.handle_new_velabet_user();

alter table public.profiles enable row level security;
alter table public.demo_wallets enable row level security;
alter table public.demo_rounds enable row level security;
alter table public.demo_bets enable row level security;
alter table public.demo_ledger enable row level security;

-- Players can read their own profile/wallet/history. They cannot directly
-- update balances or write ledger entries. Server-side settlement must use
-- trusted Edge Functions with the service role kept off the browser.
create policy "read own profile" on public.profiles for select to authenticated
using (id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');

create policy "read own wallet" on public.demo_wallets for select to authenticated
using (user_id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');

create policy "read rounds" on public.demo_rounds for select to authenticated using (true);
create policy "read own bets" on public.demo_bets for select to authenticated
using (user_id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');

create policy "read own ledger" on public.demo_ledger for select to authenticated
using (user_id = (select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role') = 'admin');

-- No client INSERT/UPDATE/DELETE policies are granted for wallets, ledger,
-- bets or rounds. Add controlled server-side functions only after review.
revoke all on public.profiles, public.demo_wallets, public.demo_rounds,
  public.demo_bets, public.demo_ledger from anon;
grant select on public.profiles, public.demo_wallets, public.demo_rounds,
  public.demo_bets, public.demo_ledger to authenticated;

-- IMPORTANT: assign admin through Supabase Auth app_metadata from a trusted
-- server/admin console only. Never accept a client-editable user_metadata role.
