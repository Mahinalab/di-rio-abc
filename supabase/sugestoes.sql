-- Caixinha de sugestões do app. Rode uma vez no SQL Editor do Supabase.
-- As respostas ficam na tabela abc_sugestoes (veja em Table Editor).
create table if not exists abc_sugestoes(id bigserial primary key, criado timestamptz default now(), usuario text, texto text not null, ip text);
alter table abc_sugestoes enable row level security;
create or replace function abc_sugerir(usuario text, texto text) returns text language plpgsql security definer set search_path = public as $$
declare t text := left(trim(coalesce(abc_sugerir.texto, '')), 2000);
begin
  if length(t) < 2 then return 'vazio'; end if;
  if (select count(*) from abc_sugestoes s where s.ip = abc_ip() and s.criado > now() - interval '1 hour') >= 5 then return 'muitas'; end if;
  insert into abc_sugestoes(usuario, texto, ip) values (left(abc_sugerir.usuario, 40), t, abc_ip());
  return 'ok';
end $$;
revoke all on function abc_sugerir(text, text) from public;
grant execute on function abc_sugerir(text, text) to anon, authenticated;
