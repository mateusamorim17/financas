-- Banco do app Finanças. Já foi aplicado no projeto "financas" do Supabase; fica aqui para consulta ou para montar outro projeto igual.
-- Cada lançamento, cartão, meta ou investimento é uma linha, e cada pessoa só alcança as próprias linhas.
create table public.financas_registros (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  k text not null check (k ~ '^[a-z]_[A-Za-z0-9_-]{1,80}$'),
  v text not null check (char_length(v) <= 6000 and v ~ '^[0-9]{1,16}(\.[0-9]{1,12})?\|'),
  em timestamptz not null default clock_timestamp(),
  primary key (user_id, k)
);
create index financas_registros_em on public.financas_registros (user_id, em);

alter table public.financas_registros enable row level security;
revoke all on table public.financas_registros from anon, authenticated, public;
grant select, insert, update, delete on table public.financas_registros to authenticated;
create policy "ler o que é seu" on public.financas_registros for select to authenticated using ((select auth.uid()) = user_id);
create policy "gravar o que é seu" on public.financas_registros for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "mudar o que é seu" on public.financas_registros for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "apagar o que é seu" on public.financas_registros for delete to authenticated using ((select auth.uid()) = user_id);

-- Carimba a hora do banco e ignora uma versão mais velha que a que já está guardada.
create function public.financas_carimbar() returns trigger language plpgsql set search_path = '' as $$
begin
  if tg_op = 'UPDATE' and split_part(new.v, '|', 1)::numeric < split_part(old.v, '|', 1)::numeric then
    return null;
  end if;
  new.em := clock_timestamp();
  return new;
end;
$$;
revoke all on function public.financas_carimbar() from public, anon, authenticated;
create trigger financas_carimbar before insert or update on public.financas_registros for each row execute function public.financas_carimbar();

-- A própria pessoa apaga a conta dela. As linhas saem junto.
create function public.financas_apagar_conta() returns void language sql security definer set search_path = '' as $$
  delete from auth.users where id = (select auth.uid());
$$;
revoke all on function public.financas_apagar_conta() from public, anon;
grant execute on function public.financas_apagar_conta() to authenticated;
