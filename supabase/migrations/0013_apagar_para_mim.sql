-- "Apagar para mim" nas conversas, como no WhatsApp.
-- Rode depois de 0012_cobrancas.sql.
--
-- A mensagem original continua no banco e as outras pessoas seguem vendo.
-- Esta tabela so registra quem escondeu qual mensagem da propria tela.

create table if not exists public.mensagens_ocultas (
  id uuid primary key default gen_random_uuid(),
  usuario_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  mensagem_predio_id uuid references public.mensagens_predio(id) on delete cascade,
  mensagem_direta_id uuid references public.mensagens_diretas(id) on delete cascade,
  apagada_em timestamptz not null default now(),
  constraint mensagens_ocultas_uma_mensagem check (num_nonnulls(mensagem_predio_id, mensagem_direta_id) = 1),
  constraint mensagens_ocultas_predio_unica unique (usuario_id, mensagem_predio_id),
  constraint mensagens_ocultas_direta_unica unique (usuario_id, mensagem_direta_id)
);

create index if not exists mensagens_ocultas_predio_idx on public.mensagens_ocultas (mensagem_predio_id);
create index if not exists mensagens_ocultas_direta_idx on public.mensagens_ocultas (mensagem_direta_id);

alter table public.mensagens_ocultas enable row level security;

-- Cada pessoa so ve, cria e desfaz as proprias marcacoes.
drop policy if exists "mensagens_ocultas: dono ve" on public.mensagens_ocultas;
create policy "mensagens_ocultas: dono ve"
  on public.mensagens_ocultas for select to authenticated
  using (usuario_id = (select auth.uid()));

drop policy if exists "mensagens_ocultas: dono apaga para si" on public.mensagens_ocultas;
create policy "mensagens_ocultas: dono apaga para si"
  on public.mensagens_ocultas for insert to authenticated
  with check (usuario_id = (select auth.uid()));

drop policy if exists "mensagens_ocultas: dono desfaz" on public.mensagens_ocultas;
create policy "mensagens_ocultas: dono desfaz"
  on public.mensagens_ocultas for delete to authenticated
  using (usuario_id = (select auth.uid()));
