-- Foto dos pets, enviada pelo morador.
-- Rode depois de 0013_apagar_para_mim.sql.

alter table public.pets add column if not exists foto_url text;

-- Espaco de arquivos so para fotos de pets. Publico para leitura, como as fotos
-- de perfil, porque a portaria precisa ver a foto para reconhecer o animal.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('pets', 'pets', true, 5242880, array['image/jpeg', 'image/png', 'image/webp', 'image/heic'])
on conflict (id) do nothing;

-- Cada morador so envia, ve e apaga arquivos dentro da pasta com o proprio id.
drop policy if exists "pets-fotos: dono envia" on storage.objects;
create policy "pets-fotos: dono envia"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'pets' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "pets-fotos: dono ve os proprios arquivos" on storage.objects;
create policy "pets-fotos: dono ve os proprios arquivos"
  on storage.objects for select to authenticated
  using (bucket_id = 'pets' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "pets-fotos: dono apaga" on storage.objects;
create policy "pets-fotos: dono apaga"
  on storage.objects for delete to authenticated
  using (bucket_id = 'pets' and (storage.foldername(name))[1] = (select auth.uid())::text);
