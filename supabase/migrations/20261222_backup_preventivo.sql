-- MEU CAPITAL — estrutura inicial segura de dados financeiros
-- Execute no SQL Editor do projeto Supabase antes de habilitar cadastros reais.
-- Não contém dados de usuário e não usa service_role.
-- A tabela guarda uma única linha por usuário autenticado.

begin;

create table if not exists public.user_financial_data (
  user_id uuid primary key references auth.users (id) on delete cascade,
  payload jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now(),
  constraint user_financial_data_payload_is_object
    check (jsonb_typeof(payload) = 'object')
);

alter table public.user_financial_data enable row level security;
alter table public.user_financial_data force row level security;

revoke all on table public.user_financial_data from public, anon, authenticated;
grant select, insert, update, delete on table public.user_financial_data to authenticated;

drop policy if exists "Users can read their own financial data" on public.user_financial_data;
create policy "Users can read their own financial data"
  on public.user_financial_data for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Users can create their own financial data" on public.user_financial_data;
create policy "Users can create their own financial data"
  on public.user_financial_data for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can update their own financial data" on public.user_financial_data;
create policy "Users can update their own financial data"
  on public.user_financial_data for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Users can delete their own financial data" on public.user_financial_data;
create policy "Users can delete their own financial data"
  on public.user_financial_data for delete to authenticated
  using ((select auth.uid()) = user_id);

create or replace function public.meu_capital_set_updated_at()
returns trigger
language plpgsql
set search_path = pg_catalog
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists meu_capital_set_updated_at on public.user_financial_data;
create trigger meu_capital_set_updated_at
  before update on public.user_financial_data
  for each row execute function public.meu_capital_set_updated_at();

commit;

-- Verificação pós-execução (somente leitura):
select
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relname = 'user_financial_data';

select policyname, cmd, roles, qual, with_check
from pg_policies
where schemaname = 'public' and tablename = 'user_financial_data'
order by policyname;

select count(*) as financial_rows
from public.user_financial_data;
