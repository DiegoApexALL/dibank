-- Cartões e Contas: tabelas por usuário, com RLS (cada login só vê os próprios dados)
create table public.cartoes (
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  nome text not null check (char_length(nome) between 1 and 40),
  venc smallint check (venc between 1 and 31),
  cor text check (cor ~ '^#[0-9a-fA-F]{6}$'),
  criado_em timestamptz not null default now(),
  primary key (owner_id, id)
);
create table public.pessoas (
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  nome text not null default '' check (char_length(nome) <= 40),
  tel text not null default '',
  pix text not null default '',
  dono boolean not null default false,
  env jsonb not null default '{}'::jsonb,
  criado_em timestamptz not null default now(),
  primary key (owner_id, id)
);
create table public.despesas (
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  tipo text not null default 'parc' check (tipo in ('parc','fixa')),
  descricao text not null check (char_length(descricao) between 1 and 80),
  total bigint not null check (total > 0),
  n integer not null default 1 check (n between 1 and 72),
  cartao_id text not null,
  pessoa_id text not null,
  mes1 text not null check (mes1 ~ '^\d{4}-\d{2}$'),
  ate text check (ate ~ '^\d{4}-\d{2}$'),
  pagas jsonb not null default '{}'::jsonb,
  criado bigint,
  criado_em timestamptz not null default now(),
  primary key (owner_id, id),
  foreign key (owner_id, cartao_id) references public.cartoes(owner_id, id),
  foreign key (owner_id, pessoa_id) references public.pessoas(owner_id, id)
);
create table public.ganhos (
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  id text not null,
  descricao text not null check (char_length(descricao) between 1 and 60),
  valor bigint not null check (valor > 0),
  mes text not null check (mes ~ '^\d{4}-\d{2}$'),
  fixa boolean not null default false,
  ate text check (ate ~ '^\d{4}-\d{2}$'),
  criado_em timestamptz not null default now(),
  primary key (owner_id, id)
);
create index on public.despesas (owner_id, cartao_id);
create index on public.despesas (owner_id, pessoa_id);

do $$ declare t text; begin
  foreach t in array array['cartoes','pessoas','despesas','ganhos'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('create policy "dono le" on public.%I for select to authenticated using ((select auth.uid()) = owner_id)', t);
    execute format('create policy "dono cria" on public.%I for insert to authenticated with check ((select auth.uid()) = owner_id)', t);
    execute format('create policy "dono altera" on public.%I for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id)', t);
    execute format('create policy "dono apaga" on public.%I for delete to authenticated using ((select auth.uid()) = owner_id)', t);
    execute format('alter publication supabase_realtime add table public.%I', t);
  end loop;
end $$;
