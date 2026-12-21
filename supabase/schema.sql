-- MEU CAPITAL: armazenamento privado por usuário
-- Execute este script no SQL Editor do Supabase antes de ativar a sincronização.

create table if not exists public.user_financial_data (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.user_financial_data enable row level security;

drop policy if exists "Users can read own financial data" on public.user_financial_data;
create policy "Users can read own financial data"
on public.user_financial_data for select
to authenticated
using (auth.uid() = user_id);

drop policy if exists "Users can insert own financial data" on public.user_financial_data;
create policy "Users can insert own financial data"
on public.user_financial_data for insert
to authenticated
with check (auth.uid() = user_id);

drop policy if exists "Users can update own financial data" on public.user_financial_data;
create policy "Users can update own financial data"
on public.user_financial_data for update
to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id);

grant select, insert, update on public.user_financial_data to authenticated;
