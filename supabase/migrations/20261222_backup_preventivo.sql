-- MEU CAPITAL — backup preventivo não destrutivo
-- Execute manualmente no SQL Editor do Supabase, somente após revisar este arquivo.
-- Este script NÃO altera nem apaga public.user_financial_data.
-- Cada execução adiciona uma nova fotografia dos registros existentes.

do $$
begin
  if to_regclass('public.user_financial_data') is null then
    raise exception 'Tabela public.user_financial_data não encontrada. Nenhuma alteração foi realizada.';
  end if;
end $$;

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

create table if not exists private.meu_capital_backup_20261222 (
  backup_id bigint generated always as identity primary key,
  backed_up_at timestamptz not null default now(),
  user_id uuid not null,
  payload jsonb not null,
  source_updated_at timestamptz
);

revoke all on table private.meu_capital_backup_20261222 from public, anon, authenticated;

insert into private.meu_capital_backup_20261222 (user_id, payload, source_updated_at)
select user_id, payload, updated_at
from public.user_financial_data;

-- Verificação: compare estes totais com a tabela de origem.
select
  (select count(*) from public.user_financial_data) as source_rows,
  (select count(*) from private.meu_capital_backup_20261222) as backup_rows,
  (select count(distinct user_id) from private.meu_capital_backup_20261222) as backed_up_users;

-- Verificação de RLS e políticas existentes (consulta somente leitura).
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
